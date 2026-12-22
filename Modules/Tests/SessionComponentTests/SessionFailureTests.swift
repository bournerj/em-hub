import LocalStore
import Testing

@testable import SessionComponent

struct SessionFailureTests {
    @Test func aDatabaseThatCannotBeSetUpIsUnavailable() async throws {
        let database = try LocalDatabase()
        // Something else already has the name, so the first migration fails.
        try await database.execute("CREATE TABLE accounts (id TEXT)")
        let session = SessionComponentAssembler(source: .local(database))
        await #expect(throws: SessionError.unavailable) { try await session.listAccounts() }
        await #expect(throws: SessionError.unavailable) { try await session.getViewer() }
        await #expect(throws: SessionError.unavailable) { try await session.signIn(accountID: "sam") }
        await #expect(throws: SessionError.unavailable) { try await session.signOut() }
    }

    @Test func losingTheAccountsMakesListingThemUnavailable() async throws {
        let database = try LocalDatabase()
        let session = SessionComponentAssembler(source: .local(database))
        _ = try await session.listAccounts()
        try await database.execute("DROP TABLE accounts")
        await #expect(throws: SessionError.unavailable) { try await session.listAccounts() }
    }

    @Test func losingTheSessionMakesSigningInAndOutUnavailable() async throws {
        let database = try LocalDatabase()
        let session = SessionComponentAssembler(source: .local(database))
        _ = try await session.listAccounts()
        try await database.execute("DROP TABLE session")
        await #expect(throws: SessionError.unavailable) { try await session.getViewer() }
        await #expect(throws: SessionError.unavailable) { try await session.signIn(accountID: "sam") }
        await #expect(throws: SessionError.unavailable) { try await session.signOut() }
    }

    @Test func theRepositoryRefusesAnUnknownAccountItself() async throws {
        let repository = LocalSessionRepository(database: try LocalDatabase())
        await #expect(throws: SessionRepositoryError.unknownAccount) { try await repository.signIn(accountID: "nobody") }
        #expect(try await repository.currentAccountID() == nil)
    }
}
