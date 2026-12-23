import Foundation
import LocalStore
import Testing

@testable import ActionsComponent

/// 17 December 2026, midday.
private let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

private func repository(
    _ audience: ActionsAudience = .engineeringManager(team: "Payments"), owner: String = "sam", database: LocalDatabase? = nil,
    now: Date = december17
) -> LocalActionsRepository {
    LocalActionsRepository(
        database: database ?? (try! LocalDatabase()), ownerID: owner, audience: audience, delay: .zero, now: { now }
    )
}

private struct FailingRepository: ActionsRepository {
    func openActions() async throws(ActionsRepositoryError) -> [OpenAction] { throw .unavailable }
    func doneActions(limit: Int) async throws(ActionsRepositoryError) -> [DoneAction] { throw .unavailable }
    func add(_ action: NewAction) async throws(ActionsRepositoryError) { throw .unavailable }
    func complete(id: String) async throws(ActionsRepositoryError) { throw .unavailable }
    func reopen(id: String) async throws(ActionsRepositoryError) { throw .unavailable }
}

struct LoadActionsTests {
    @Test func returnsActionsSoonestFirstAndGroupedByDueDate() async throws {
        let overview = try await LoadActionsUseCase(repository: repository(), audience: .engineeringManager(team: "Payments"))()
        #expect(overview.actions.count == 5)
        #expect(overview.sections.map(\.group) == [.today, .thisWeek, .later])
        #expect(overview.sections.map(\.actions.count) == [2, 2, 1])
        #expect(overview.actions.map(\.due) == overview.actions.map(\.due).sorted())
    }

    @Test func headOfEngineeringGetsTheirOwnList() async throws {
        let overview = try await LoadActionsUseCase(repository: repository(.headOfEngineering), audience: .headOfEngineering)()
        #expect(overview.audience == .headOfEngineering)
        #expect(overview.actions.count == 3)
        #expect(overview.actions.first?.source == .escalation)
    }

    @Test func mapsRepositoryErrors() async {
        let useCase = LoadActionsUseCase(repository: FailingRepository(), audience: .engineeringManager(team: "Payments"))
        await #expect(throws: ActionsError.unavailable) { try await useCase() }
    }
}

struct AddActionTests {
    private let source = ActionSource.area(.finance)

    @Test func theTitleHasNoSpacesAroundItAndCannotBeEmpty() {
        #expect(NewAction(title: "  Ask Tom \n", source: source, due: december17)?.title == "Ask Tom")
        #expect(NewAction(title: " \n ", source: source, due: december17) == nil)
        #expect(NewAction.cleaned("") == nil)
    }

    @Test func aNewActionJoinsTheListForItsDayAndCanBeCompleted() async throws {
        let repository = repository()
        let due = december17 + 86400
        let load = LoadActionsUseCase(repository: repository, audience: .engineeringManager(team: "Payments"))
        try await AddActionUseCase(repository: repository)(try #require(NewAction(title: "Ask Tom", source: source, due: due)))
        let overview = try await load()
        #expect(overview.actions.count == 6)
        let added = try #require(overview.actions.first { $0.title == "Ask Tom" })
        #expect(added.source == source)
        #expect(added.due == Calendar.current.startOfDay(for: due))
        #expect(added.dueIn == .seconds(86400))
        #expect(added.group == .thisWeek)
        try await repository.complete(id: added.id)
        #expect(try await load().done.map(\.title) == ["Ask Tom"])
    }

    @Test func addingFirstStillKeepsTheStartingListAndTwoAlikeAreSeparate() async throws {
        let database = try LocalDatabase()
        let sam = repository(owner: "sam", database: database)
        let action = try #require(NewAction(title: "Ask Tom", source: .escalation, due: december17))
        try await sam.add(action)
        try await sam.add(action)
        let actions = try await sam.openActions()
        #expect(actions.count == 7)
        #expect(Set(actions.map(\.id)).count == 7)
        #expect(try await repository(owner: "ines", database: database).openActions().count == 5)
    }

    @Test func mapsRepositoryErrors() async throws {
        let action = try #require(NewAction(title: "Ask Tom", source: source, due: december17))
        await #expect(throws: ActionsError.unavailable) { try await AddActionUseCase(repository: FailingRepository())(action) }
    }
}

struct CompleteActionTests {
    @Test func completedActionsLeaveTheList() async throws {
        let repository = repository()
        let load = LoadActionsUseCase(repository: repository, audience: .engineeringManager(team: "Payments"))
        try await CompleteActionUseCase(repository: repository)(id: "ledger-owner")
        let overview = try await load()
        #expect(overview.actions.count == 4)
        #expect(!overview.actions.contains { $0.id == "ledger-owner" })
    }

    @Test func completingAnUnknownActionFails() async {
        await #expect(throws: ActionsError.notFound) { try await CompleteActionUseCase(repository: repository())(id: "nope") }
    }

    @Test func completingTwiceFailsTheSecondTime() async throws {
        let useCase = CompleteActionUseCase(repository: repository())
        try await useCase(id: "pay-482")
        await #expect(throws: ActionsError.notFound) { try await useCase(id: "pay-482") }
    }

    @Test func mapsRepositoryErrors() async {
        await #expect(throws: ActionsError.unavailable) { try await CompleteActionUseCase(repository: FailingRepository())(id: "x") }
    }
}

struct OpenActionTests {
    private func action(dueIn days: Int) -> OpenAction {
        OpenAction(id: "a", title: "t", source: .escalation, due: .now, dueIn: .seconds(days * 86400))
    }

    @Test func overdueIsUrgentAndTodayNeedsAttention() {
        #expect(action(dueIn: -1).tone == .bad)
        #expect(action(dueIn: 0).tone == .warn)
        #expect(action(dueIn: 3).tone == .neutral)
    }

    @Test func groupsFollowTheDueDate() {
        #expect(action(dueIn: -3).group == .today)
        #expect(action(dueIn: 0).group == .today)
        #expect(action(dueIn: 7).group == .thisWeek)
        #expect(action(dueIn: 8).group == .later)
    }
}

struct LocalActionsTests {
    @Test func eachAccountHasItsOwnList() async throws {
        let database = try LocalDatabase()
        let sam = repository(owner: "sam", database: database)
        let morgan = repository(.headOfEngineering, owner: "morgan", database: database)
        #expect(try await sam.openActions().count == 5)
        #expect(try await morgan.openActions().count == 3)
        try await sam.complete(id: "ledger-owner")
        #expect(try await sam.openActions().count == 4)
        #expect(try await morgan.openActions().count == 3)
    }

    @Test func twoAccountsCompleteTheirOwnCopiesIndependently() async throws {
        let database = try LocalDatabase()
        let sam = repository(owner: "sam", database: database)
        let ines = repository(owner: "ines", database: database)
        try await sam.complete(id: "pay-482")
        #expect(try await ines.openActions().contains { $0.id == "pay-482" })
    }

    @Test func completedActionsAreKeptWithWhenTheyWereDone() async throws {
        let database = try LocalDatabase()
        try await repository(database: database).complete(id: "pay-482")
        let rows = try await database.query("SELECT completed_at FROM actions WHERE action_id = 'pay-482' AND owner_id = 'sam'")
        #expect(rows.first?.date("completed_at") == december17)
    }

    @Test func completingTwiceOrSomethingUnknownIsNotFound() async throws {
        let repository = repository()
        try await repository.complete(id: "pay-482")
        await #expect(throws: ActionsRepositoryError.notFound) { try await repository.complete(id: "pay-482") }
        await #expect(throws: ActionsRepositoryError.notFound) { try await repository.complete(id: "missing") }
    }

    @Test func completionSurvivesReopeningTheDatabaseFile() async throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "em-hub-\(UUID().uuidString)", directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "db.sqlite")
        try await repository(database: try LocalDatabase(url: url)).complete(id: "pay-482")
        let reopened = try await repository(database: try LocalDatabase(url: url)).openActions()
        #expect(reopened.count == 4 && !reopened.contains { $0.id == "pay-482" })
    }

    @Test func dueDatesAreWorkedOutFromToday() async throws {
        let actions = try await repository().openActions()
        #expect(actions.first { $0.id == "ledger-owner" }?.dueIn == .zero)
        #expect(actions.first { $0.id == "leo-review" }?.dueIn == .seconds(4 * 86400))
    }
}

struct DoneActionsTests {
    private let hour: TimeInterval = 3600

    @Test func startsEmpty() async throws {
        let overview = try await LoadActionsUseCase(repository: repository(), audience: .engineeringManager(team: "Payments"))()
        #expect(overview.done.isEmpty)
    }

    @Test func completedActionsAppearNewestFirstWithWhenTheyWereDone() async throws {
        let database = try LocalDatabase()
        try await repository(database: database, now: december17).complete(id: "pay-482")
        try await repository(database: database, now: december17 + hour).complete(id: "ledger-owner")
        let overview = try await LoadActionsUseCase(repository: repository(database: database), audience: .engineeringManager(team: "Payments"))()
        #expect(overview.done.map(\.id) == ["ledger-owner", "pay-482"])
        #expect(overview.done.map(\.completed) == [december17 + hour, december17])
    }

    @Test func aDoneActionKeepsWhereItCameFrom() async throws {
        let repository = repository()
        let before = try await repository.openActions().first { $0.id == "pay-482" }
        try await repository.complete(id: "pay-482")
        let done = try await repository.doneActions(limit: 10).first
        #expect(done?.source == before?.source)
        #expect(done?.title == before?.title)
    }

    @Test func openActionsDoNotAppearInTheDoneList() async throws {
        let repository = repository()
        try await repository.complete(id: "pay-482")
        #expect(try await repository.doneActions(limit: 10).count == 1)
        #expect(try await repository.openActions().count == 4)
    }

    @Test func theListIsLimitedToTheMostRecent() async throws {
        let database = try LocalDatabase()
        let ids = ["pay-482", "ledger-owner", "leo-review"]
        for (index, id) in ids.enumerated() {
            try await repository(database: database, now: december17 + hour * Double(index)).complete(id: id)
        }
        let latest = try await repository(database: database).doneActions(limit: 2)
        #expect(latest.map(\.id) == ["leo-review", "ledger-owner"])
    }

    @Test func eachAccountSeesOnlyItsOwnDoneActions() async throws {
        let database = try LocalDatabase()
        try await repository(owner: "sam", database: database).complete(id: "pay-482")
        #expect(try await repository(.headOfEngineering, owner: "morgan", database: database).doneActions(limit: 10).isEmpty)
    }

    @Test func mapsRepositoryErrors() async {
        await #expect(throws: ActionsError.unavailable) {
            try await LoadActionsUseCase(repository: FailingRepository(), audience: .engineeringManager(team: "Payments"))()
        }
    }
}

struct ReopenActionTests {
    @Test func aReopenedActionLeavesDoneAndIsOpenAgain() async throws {
        let repository = repository()
        try await CompleteActionUseCase(repository: repository)(id: "pay-482")
        try await ReopenActionUseCase(repository: repository)(id: "pay-482")
        let overview = try await LoadActionsUseCase(repository: repository, audience: .engineeringManager(team: "Payments"))()
        #expect(overview.done.isEmpty)
        #expect(overview.actions.count == 5)
        #expect(overview.actions.contains { $0.id == "pay-482" })
    }

    @Test func itComesBackWithItsOriginalDueDateAndSource() async throws {
        let repository = repository()
        let before = try await repository.openActions().first { $0.id == "leo-review" }
        try await repository.complete(id: "leo-review")
        try await repository.reopen(id: "leo-review")
        #expect(try await repository.openActions().first { $0.id == "leo-review" } == before)
    }

    @Test func itCanBeCompletedAgain() async throws {
        let repository = repository()
        try await repository.complete(id: "pay-482")
        try await repository.reopen(id: "pay-482")
        try await repository.complete(id: "pay-482")
        #expect(try await repository.doneActions(limit: 10).map(\.id) == ["pay-482"])
    }

    @Test func anActionThatIsStillOpenOrUnknownIsNotFound() async throws {
        let useCase = ReopenActionUseCase(repository: repository())
        await #expect(throws: ActionsError.notFound) { try await useCase(id: "pay-482") }
        await #expect(throws: ActionsError.notFound) { try await useCase(id: "missing") }
    }

    @Test func reopeningTwiceFailsTheSecondTime() async throws {
        let repository = repository()
        try await repository.complete(id: "pay-482")
        let useCase = ReopenActionUseCase(repository: repository)
        try await useCase(id: "pay-482")
        await #expect(throws: ActionsError.notFound) { try await useCase(id: "pay-482") }
    }

    @Test func onlyTheOwnersCopyIsReopened() async throws {
        let database = try LocalDatabase()
        let sam = repository(owner: "sam", database: database)
        let ines = repository(owner: "ines", database: database)
        try await sam.complete(id: "pay-482")
        try await ines.complete(id: "pay-482")
        try await sam.reopen(id: "pay-482")
        #expect(try await ines.doneActions(limit: 10).map(\.id) == ["pay-482"])
    }

    @Test func mapsRepositoryErrors() async {
        await #expect(throws: ActionsError.unavailable) { try await ReopenActionUseCase(repository: FailingRepository())(id: "x") }
    }
}

struct TeamActionsTests {
    @Test func eachTeamsManagerStartsWithTheirOwnList() async throws {
        let database = try LocalDatabase()
        var seen: Set<String> = []
        for (owner, team) in [("sam", "Payments"), ("ines", "Identity"), ("dev", "Mobile"), ("robin", "Data")] {
            let actions = try await repository(.engineeringManager(team: team), owner: owner, database: database).openActions()
            #expect(actions.contains { $0.source == .area(.people) })
            for action in actions { #expect(seen.insert(action.id).inserted) }
        }
    }

    @Test func aManagerWithNoTeamStartsWithNothing() async throws {
        #expect(try await repository(.engineeringManager(team: "")).openActions().isEmpty)
    }
}
