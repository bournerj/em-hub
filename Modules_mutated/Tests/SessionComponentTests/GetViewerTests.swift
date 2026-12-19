import LocalStore
import Testing

@testable import SessionComponent

struct SessionTests {
    private func assembler() throws -> SessionComponentAssembler {
        SessionComponentAssembler(source: .local(try LocalDatabase()))
    }

    @Test func listsTheTestAccountsWithManagersFirst() async throws {
        let accounts = try await assembler().listAccounts()
        #expect(accounts.map(\.name) == ["Sam Okafor", "Ines Rao", "Dev Patel", "Robin Hale", "Morgan Ellis"])
        #expect(accounts.first?.role == .engineeringManager(team: "Payments"))
        #expect(accounts.last?.role == .headOfEngineering(teamCount: 4))
    }

    @Test func managersReportToTheHeadAndTheHeadToNobody() async throws {
        let accounts = try await assembler().listAccounts()
        #expect(accounts.dropLast().allSatisfy { $0.reportsTo == "morgan" })
        #expect(accounts.last?.reportsTo == nil)
    }

    @Test func nobodyIsSignedInAtFirst() async throws {
        #expect(try await assembler().getViewer() == nil)
    }

    @Test func signingInIsRememberedAndSigningOutForgetsIt() async throws {
        let assembler = try assembler()
        let viewer = try await assembler.signIn(accountID: "morgan")
        #expect(viewer.name == "Morgan Ellis")
        #expect(try await assembler.getViewer() == viewer)
        try await assembler.signOut()
        #expect(try await assembler.getViewer() == nil)
    }

    @Test func anUnknownAccountCannotSignIn() async throws {
        await #expect(throws: SessionError.unknownAccount) { try await assembler().signIn(accountID: "nobody") }
    }

    @Test func theSignInSurvivesReopeningTheDatabase() async throws {
        let database = try LocalDatabase()
        _ = try await SessionComponentAssembler(source: .local(database)).signIn(accountID: "dev")
        #expect(try await SessionComponentAssembler(source: .local(database)).getViewer()?.id == "dev")
    }
}
