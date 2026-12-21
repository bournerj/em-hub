import ActionsComponent
import DeliveryComponent
import GoalsComponent
import LocalStore
import PeopleComponent
import RisksComponent
import ServiceComponent
import SessionComponent
import Testing
import TodayComponent

/// Builds the app's real composition root for a signed-in account and checks
/// what it can load. Each component tests its own rules; these check that the
/// app tells each one the right thing about who is looking.
@MainActor
struct RoleAccessTests {
    private let database: LocalDatabase

    init() throws { database = try LocalDatabase() }

    /// Signs in as a test account, the way the app does.
    private func signIn(_ id: String) async throws -> CompositionRoot {
        let session = SessionComponentAssembler(source: .local(database))
        let viewer = try await session.signIn(accountID: id)
        let boss = try await session.listAccounts().first { $0.id == viewer.reportsTo }?.name
        return CompositionRoot(viewer: viewer, reportsToName: boss, database: database)
    }

    // MARK: People

    @Test func aManagerCanOpenPersonalInformation() async throws {
        let people = try await signIn("sam").peopleComponentAssembler
        let overview = try await people.loadPeople()
        let first = try #require(overview.people.first)
        #expect(try await people.loadPerson(id: first.id).id == first.id)
    }

    @Test func theHeadOfEngineeringCannotOpenPersonalInformation() async throws {
        let id = try #require(try await signIn("sam").peopleComponentAssembler.loadPeople().people.first?.id)
        let people = try await signIn("morgan").peopleComponentAssembler
        await #expect(throws: PeopleError.notPermitted) { try await people.loadPeople() }
        await #expect(throws: PeopleError.notPermitted) { try await people.loadPerson(id: id) }
    }

    @Test func aManagerCannotOpenAnotherTeamsPeople() async throws {
        let sams = try await signIn("sam").peopleComponentAssembler.loadPeople().people.map(\.id)
        let people = try await signIn("dev").peopleComponentAssembler
        let devs = try await people.loadPeople().people.map(\.id)
        #expect(!devs.isEmpty)
        #expect(Set(devs).isDisjoint(with: sams))
        await #expect(throws: PeopleError.notFound) { try await people.loadPerson(id: try #require(sams.first)) }
    }

    @Test func theHeadOfEngineeringsRollupNamesNobody() async throws {
        var names: Set<String> = []
        for manager in ["sam", "ines", "dev", "robin"] {
            let overview = try await signIn(manager).peopleComponentAssembler.loadPeople()
            names.formUnion(overview.people.map(\.name) + overview.succession.compactMap(\.successor))
        }
        #expect(names.count == 30)
        let rollup = try await signIn("morgan").peopleComponentAssembler.loadPeopleRollup()
        #expect(!rollup.gaps.isEmpty)
        let everything = String(describing: rollup)
        for name in names { #expect(!everything.contains(name)) }
    }

    // MARK: Risks and goals

    @Test func aManagerSeesOnlyTheirOwnTeamsRisks() async throws {
        let overview = try await signIn("ines").risksComponentAssembler.loadRisks()
        #expect(overview.audience == .engineeringManager(team: "Identity"))
        #expect(!overview.risks.isEmpty)
        #expect(overview.risks.allSatisfy { $0.teams.contains("Identity") })
    }

    @Test func theHeadOfEngineeringSeesOnlySharedOrEscalatedRisks() async throws {
        let overview = try await signIn("morgan").risksComponentAssembler.loadRisks()
        #expect(overview.audience == .headOfEngineering)
        #expect(!overview.risks.isEmpty)
        #expect(!overview.risks.contains { $0.sharing == .teamOnly })
    }

    @Test func aManagerSeesOnlyTheirOwnTeamsGoals() async throws {
        let overview = try await signIn("sam").goalsComponentAssembler.loadGoals()
        #expect(Set(overview.companyObjectives.flatMap(\.teamObjectives).map(\.team)) == ["Payments"])
    }

    @Test func theHeadOfEngineeringSeesEveryTeamsGoals() async throws {
        let overview = try await signIn("morgan").goalsComponentAssembler.loadGoals()
        #expect(overview.audience == .headOfEngineering)
        #expect(Set(overview.companyObjectives.flatMap(\.teamObjectives).map(\.team)).count > 1)
    }

    // MARK: My actions

    @Test func eachPersonHasTheirOwnActions() async throws {
        let sam = try await signIn("sam").actionsComponentAssembler
        let mine = try await sam.loadActions()
        #expect(mine.audience == .engineeringManager(team: "Payments"))
        try await sam.completeAction(id: try #require(mine.actions.first).id)
        #expect(try await sam.loadActions().done.count == 1)

        let head = try await signIn("morgan").actionsComponentAssembler.loadActions()
        #expect(head.audience == .headOfEngineering)
        #expect(head.done.isEmpty)
    }

    // MARK: Figures kept per team

    @Test(arguments: [("dev", "team:Mobile", "team:Mobile"), ("morgan", "all", "web")])
    func deliveryAndServiceReadTheSignedInPersonsFigures(id: String, leadTime: String, downtime: String) async throws {
        let root = try await signIn(id)
        _ = try await root.deliveryComponentAssembler.loadDelivery()
        _ = try await root.serviceComponentAssembler.loadService()
        let store = MeasurementStore(database: database)
        #expect(try await store.scopes(metric: "lead_time.median_days") == [leadTime])
        #expect(try await store.scopes(metric: "downtime.minutes") == [downtime])
    }

    // MARK: Today

    @Test func anEscalationReachesTheHeadWithTheManagersNameAndTeam() async throws {
        let today = try await signIn("dev").todayComponentAssembler
        let itemID = try await todayItems(today).first { $0.level != .escalated }?.id
        try await today.escalateItem(itemID: try #require(itemID), note: "Please look at this one")

        let rollup = try await signIn("morgan").todayComponentAssembler.loadTodayRollup()
        let item = try #require(rollup.items.first { $0.detail == "Please look at this one" })
        #expect(item.teams == ["Mobile"])
        #expect(item.escalatedBy == "Dev Patel")
    }

    @Test func theSidebarCountMatchesTheViewersOwnToday() async throws {
        let dev = try await signIn("dev")
        #expect(try await sidebarCount(dev) == todayItems(dev.todayComponentAssembler).count)

        let morgan = try await signIn("morgan")
        let items = try await morgan.todayComponentAssembler.loadTodayRollup().items
        #expect(!items.isEmpty)
        #expect(await sidebarCount(morgan) == items.count)
    }

    private func sidebarCount(_ root: CompositionRoot) async -> Int? {
        for await count in root.observeAttentionCount() { return count }
        return nil
    }

    private func todayItems(_ today: TodayComponentAssembler) async throws -> [AttentionItem] {
        for await state in today.observeToday() {
            if case .loaded(let snapshot) = state { return snapshot.items }
            if case .failed = state { break }
        }
        Issue.record("Today did not load")
        return []
    }

    /// Today and My actions can be about a person, so they follow People's rule.
    @Test func noManagersTodayOrActionsMentionAnotherTeamsPeople() async throws {
        var people: [String: Set<String>] = [:]
        var words: [String: Set<String>] = [:]
        for manager in ["sam", "ines", "dev", "robin"] {
            let root = try await signIn(manager)
            people[manager] = Set(try await root.peopleComponentAssembler.loadPeople().people.compactMap {
                $0.name.split(separator: " ").first.map(String.init)
            })
            let items = try await todayItems(root.todayComponentAssembler)
            let actions = try await root.actionsComponentAssembler.loadActions().actions
            #expect(!items.isEmpty && !actions.isEmpty)
            let text = items.map { String(describing: $0) } + actions.map(\.title)
            words[manager] = Set(text.flatMap { $0.split { !$0.isLetter } }.map(String.init))
        }
        for (manager, words) in words {
            // The check can see names: each list mentions someone in the manager's own team.
            #expect(!words.isDisjoint(with: people[manager] ?? []))
            for (other, names) in people where other != manager {
                #expect(words.isDisjoint(with: names), "\(manager) sees someone in \(other)'s team")
            }
        }
    }
}
