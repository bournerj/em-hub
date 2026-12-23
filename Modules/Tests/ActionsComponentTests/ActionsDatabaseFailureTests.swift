import LocalStore
import Testing

@testable import ActionsComponent

/// What happens when the local database stops answering, or holds something this
/// version doesn't understand.
struct ActionsDatabaseFailureTests {
    private let database: LocalDatabase
    private let actions: ActionsComponentAssembler

    init() throws {
        database = try LocalDatabase()
        actions = ActionsComponentAssembler(
            source: .local(database, accountID: "sam", delay: .zero), audience: .engineeringManager(team: "Payments")
        )
    }

    @Test func everyUseCaseSaysTheListIsUnavailable() async throws {
        let id = try #require(try await actions.loadActions().actions.first).id
        try await database.execute("DROP TABLE actions")
        await #expect(throws: ActionsError.unavailable) { try await actions.loadActions() }
        let repository = LocalActionsRepository(
            database: database, ownerID: "sam", audience: .engineeringManager(team: "Payments"), delay: .zero
        )
        await #expect(throws: ActionsRepositoryError.unavailable) { try await repository.doneActions(limit: 5) }
        await #expect(throws: ActionsError.unavailable) { try await actions.completeAction(id: id) }
        await #expect(throws: ActionsError.unavailable) { try await actions.reopenAction(id: id) }
        let new = try #require(NewAction(title: "Ask Tom", source: .escalation, due: .now))
        await #expect(throws: ActionsError.unavailable) { try await actions.addAction(new) }
    }

    @Test(arguments: ["nonsense", "area:nowhere"])
    func anActionFromAnUnknownSourceIsLeftOut(source: String) async throws {
        let before = try await actions.loadActions().actions
        let id = try #require(before.first).id
        try await database.execute("UPDATE actions SET source = ? WHERE action_id = ?", [.text(source), .text(id)])
        #expect(try await actions.loadActions().actions.map(\.id) == before.map(\.id).filter { $0 != id })
    }
}
