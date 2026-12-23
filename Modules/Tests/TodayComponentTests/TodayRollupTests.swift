import EMCore
import Foundation
import LocalStore
import Testing

@testable import TodayComponent

private func makeStore() throws -> EscalationStore {
    EscalationStore(database: try LocalDatabase())
}

private struct FakeRollupRepository: TodayRollupRepository {
    var fails = false
    private let sample: SampleTodayRollupRepository

    init(fails: Bool = false) {
        self.fails = fails
        sample = SampleTodayRollupRepository(
            delay: .zero, now: { .now }, escalations: (try? makeStore())!, identity: .sampleHead
        )
    }

    func rollup() async throws(TodayRollupRepositoryError) -> TodayRollup {
        if fails { throw .unavailable }
        return try await sample.rollup()
    }

    func item(id: String) async -> HeadItem? { await sample.item(id: id) }

    func acknowledge(itemID: String) async throws(TodayRollupRepositoryError) -> HeadItem {
        if fails { throw .unavailable }
        return try await sample.acknowledge(itemID: itemID)
    }

    func reply(itemID: String, text: String) async throws(TodayRollupRepositoryError) -> HeadItem {
        if fails { throw .unavailable }
        return try await sample.reply(itemID: itemID, text: text)
    }
}

struct LoadTodayRollupTests {
    @Test func listsWhatNeedsTheHeadOfEngineeringAndEveryTeam() async throws {
        let rollup = try await LoadTodayRollupUseCase(repository: FakeRollupRepository())()
        #expect(rollup.items.map(\.level) == [.escalated, .escalated, .escalated, .incident, .threshold])
        #expect(rollup.teams.map(\.team) == ["Data", "Identity", "Mobile", "Payments"])
        #expect(rollup.items.filter { $0.level == .escalated }.allSatisfy { $0.escalatedBy != nil })
    }

    @Test func teamsAreListedAlphabeticallyAndNeverRanked() async throws {
        let rollup = try await LoadTodayRollupUseCase(repository: FakeRollupRepository())()
        #expect(rollup.teams.map(\.team) == rollup.teams.map(\.team).sorted())
    }

    @Test func mapsRepositoryErrors() async {
        await #expect(throws: TodayRollupError.unavailable) { try await LoadTodayRollupUseCase(repository: FakeRollupRepository(fails: true))() }
    }
}

struct HeadAttentionCountTests {
    private func counts(_ repository: FakeRollupRepository) async -> [Int] {
        var counts: [Int] = []
        for await count in ObserveHeadAttentionCountUseCase(repository: repository)() { counts.append(count) }
        return counts
    }

    @Test func countsTheItemsOnTheHeadsToday() async {
        #expect(await counts(FakeRollupRepository()) == [5])
    }

    @Test func anAcknowledgedItemStillCountsBecauseItStaysOnTheScreen() async throws {
        let repository = FakeRollupRepository()
        _ = try await repository.acknowledge(itemID: "sam:esc-ledger")
        #expect(await counts(repository) == [5])
    }

    @Test func givesNoCountWhenLoadingFails() async {
        #expect(await counts(FakeRollupRepository(fails: true)).isEmpty)
    }
}

struct TeamGlanceTests {
    @Test func tonesFollowTheThresholds() {
        let team = TeamGlance(team: "t", delivery: .late("x", by: .seconds(86400)), serviceSla: 0.93, securityOverdue: 1, spend: .over(0.1), size: 5, openRoles: 0)
        #expect(team.delivery.tone == .warn && team.slaTone == .warn && team.securityTone == .bad && team.spend.tone == .warn)
        let calm = TeamGlance(team: "t", delivery: .sprintOnTrack, serviceSla: 0.97, securityOverdue: 0, spend: .onBudget, size: 5, openRoles: 0)
        #expect(calm.delivery.tone == .neutral && calm.slaTone == .neutral && calm.securityTone == .neutral && calm.spend.tone == .neutral)
    }
}

struct HeadItemActionUseCaseTests {
    @Test func acknowledgingEscalationsSticks() async throws {
        let repository = FakeRollupRepository()
        let item = try await AcknowledgeHeadItemUseCase(repository: repository)(itemID: "sam:esc-ledger")
        #expect(item.isAcknowledged)
        #expect(try await repository.rollup().items.first { $0.id == "sam:esc-ledger" }?.isAcknowledged == true)
    }

    @Test func replyingAddsYourMessageTrimmedAndAcknowledges() async throws {
        let repository = FakeRollupRepository()
        let item = try await ReplyToHeadItemUseCase(repository: repository)(itemID: "sam:esc-ledger", text: "  Agreed.  ")
        #expect(item.thread.last?.text == "Agreed." && item.thread.last?.author == .headOfEngineering)
        #expect(item.thread.count == 2 && item.isAcknowledged)
    }

    @Test func anEmptyReplyIsRefused() async {
        await #expect(throws: HeadItemActionError.emptyReply) {
            try await ReplyToHeadItemUseCase(repository: FakeRollupRepository())(itemID: "sam:esc-ledger", text: "  \n ")
        }
    }

    @Test func incidentsAndThresholdsCannotBeRespondedTo() async {
        await #expect(throws: HeadItemActionError.notAnEscalation) {
            try await AcknowledgeHeadItemUseCase(repository: FakeRollupRepository())(itemID: "inc-login")
        }
        await #expect(throws: HeadItemActionError.notAnEscalation) {
            try await ReplyToHeadItemUseCase(repository: FakeRollupRepository())(itemID: "thr-spend", text: "x")
        }
    }

    @Test func unknownItemsAndFailuresAreMapped() async {
        await #expect(throws: HeadItemActionError.notFound) {
            try await AcknowledgeHeadItemUseCase(repository: FakeRollupRepository())(itemID: "nope")
        }
        await #expect(throws: HeadItemActionError.unavailable) {
            try await AcknowledgeHeadItemUseCase(repository: FakeRollupRepository(fails: true))(itemID: "sam:esc-ledger")
        }
    }
}

struct SharedEscalationTests {
    private func managerRepository(_ store: EscalationStore, _ identity: TodayIdentity = .sampleManager) -> SampleTodayRepository {
        SampleTodayRepository(delay: .zero, now: { .now }, escalations: store, identity: identity)
    }

    private func headRepository(_ store: EscalationStore) -> SampleTodayRollupRepository {
        SampleTodayRollupRepository(delay: .zero, now: { .now }, escalations: store, identity: .sampleHead)
    }

    private func loadedSnapshot(_ repository: SampleTodayRepository) async -> TodaySnapshot? {
        for await state in repository.observeToday() { if case .loaded(let snapshot) = state { return snapshot } }
        return nil
    }

    @Test func theManagersEscalationReachesTheHeadOfEngineering() async throws {
        let store = try makeStore()
        let manager = managerRepository(store)
        _ = await loadedSnapshot(manager)
        try await manager.escalate(itemID: "sup-2291", note: " Need help ")
        let item = try #require(await headRepository(store).item(id: "sam:sup-2291"))
        #expect(item.level == .escalated && item.thread.map(\.text) == ["Need help"] && !item.isAcknowledged)
        #expect(item.escalatedBy == "Sam Okafor" && item.teams == ["Payments"])
    }

    @Test func theHeadsAcknowledgementAndReplyReachTheManager() async throws {
        let store = try makeStore()
        _ = try await headRepository(store).reply(itemID: "sam:esc-ledger", text: "Agreed.")
        let snapshot = try #require(await loadedSnapshot(managerRepository(store)))
        let item = try #require(snapshot.items.first { $0.id == "esc-ledger" })
        #expect(item.level == .escalated && item.response?.isAcknowledged == true)
        #expect(item.response?.thread.last?.author == .headOfEngineering && item.response?.thread.last?.text == "Agreed.")
    }

    @Test func anEscalatedPeopleItemIsNotPersonal() async throws {
        let snapshot = try #require(await loadedSnapshot(managerRepository(try makeStore())))
        let item = try #require(snapshot.items.first { $0.id == "esc-ledger" })
        #expect(item.area == .people && !item.isPersonal)
    }

    @Test func theManagersReplyReachesTheHeadWithoutAcknowledging() async throws {
        let store = try makeStore()
        let manager = managerRepository(store)
        _ = await loadedSnapshot(manager)
        try await manager.reply(itemID: "esc-ledger", text: "It's Priya or nobody.")
        let item = try #require(await headRepository(store).item(id: "sam:esc-ledger"))
        #expect(item.thread.last?.author == .manager("Sam Okafor") && !item.isAcknowledged)
    }

    @Test func eachManagerSeesOnlyTheirOwnEscalations() async throws {
        let store = try makeStore()
        let dev = TodayIdentity(accountID: "dev", name: "Dev Patel", team: "Mobile", reportsTo: "morgan", reportsToName: "Morgan Ellis")
        let samItems = try #require(await loadedSnapshot(managerRepository(store))).items.filter { $0.level == .escalated }.map(\.id)
        let devItems = try #require(await loadedSnapshot(managerRepository(store, dev))).items.filter { $0.level == .escalated }.map(\.id)
        #expect(samItems.sorted() == ["esc-ledger", "esc-passkey"])
        #expect(devItems == ["esc-review"])
    }

    /// Two managers of one team, such as during a handover, share its items.
    @Test func twoManagersCanEscalateTheSameItem() async throws {
        let store = try makeStore()
        let dev = TodayIdentity(accountID: "dev", name: "Dev Patel", team: "Payments", reportsTo: "morgan", reportsToName: "Morgan Ellis")
        for identity in [TodayIdentity.sampleManager, dev] {
            let repository = managerRepository(store, identity)
            _ = await loadedSnapshot(repository)
            try await repository.escalate(itemID: "sup-2291", note: "")
        }
        let ids = try await headRepository(store).rollup().items.map(\.id)
        #expect(ids.contains("sam:sup-2291") && ids.contains("dev:sup-2291"))
    }

    @Test func aManagerCannotEscalateAnotherTeamsItem() async throws {
        let ines = managerRepository(try makeStore(), identity("ines", "Identity"))
        _ = await loadedSnapshot(ines)
        await #expect(throws: TodayRepositoryError.notFound) { try await ines.escalate(itemID: "probation-leo", note: "") }
    }

    private func identity(_ id: String, _ team: String) -> TodayIdentity {
        TodayIdentity(accountID: id, name: id, team: team, reportsTo: "morgan", reportsToName: "Morgan Ellis")
    }

    @Test func eachTeamHasItsOwnItemsAndFigures() async throws {
        let store = try makeStore()
        var seen: Set<String> = []
        for (id, team) in [("sam", "Payments"), ("ines", "Identity"), ("dev", "Mobile"), ("robin", "Data")] {
            let snapshot = try #require(await loadedSnapshot(managerRepository(store, identity(id, team))))
            #expect(snapshot.stats.count == 6)
            #expect(snapshot.items.contains { $0.area == .people })
            for item in snapshot.items { #expect(seen.insert(item.id).inserted) }
        }
    }

    @Test func aManagerWithNoTeamSeesNoTeamsItems() async throws {
        let snapshot = try #require(await loadedSnapshot(managerRepository(makeStore(), identity("new", ""))))
        #expect(snapshot.items.isEmpty && snapshot.stats.isEmpty)
    }

    @Test func aHeadOfEngineeringCannotAnswerSomeoneElsesEscalation() async throws {
        let store = try makeStore()
        let other = TodayIdentity(accountID: "someone-else", name: "Other", team: "", reportsTo: nil, reportsToName: nil)
        let repository = SampleTodayRollupRepository(delay: .zero, now: { .now }, escalations: store, identity: other)
        await #expect(throws: TodayRollupRepositoryError.notFound) { try await repository.acknowledge(itemID: "sam:esc-ledger") }
    }

    @Test func escalationsSurviveReopeningTheDatabaseFile() async throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "em-hub-\(UUID().uuidString)", directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "db.sqlite")
        let first = EscalationStore(database: try LocalDatabase(url: url))
        _ = try await first.acknowledge(id: "sam:esc-passkey")
        let second = EscalationStore(database: try LocalDatabase(url: url))
        #expect(try await second.record(id: "sam:esc-passkey")?.isAcknowledged == true)
        #expect(try await second.record(id: "sam:esc-ledger")?.isAcknowledged == false)
        // Seeding runs once, so reopening doesn't add the made-up escalations again.
        #expect(try await second.received(by: "morgan").count == 3)
    }

    @Test func theHeadSeesEscalationsLongestWaitingFirst() async throws {
        let items = try await headRepository(makeStore()).rollup().items
        #expect(items.prefix(3).map(\.id) == ["sam:esc-ledger", "dev:esc-review", "sam:esc-passkey"])
    }
}
