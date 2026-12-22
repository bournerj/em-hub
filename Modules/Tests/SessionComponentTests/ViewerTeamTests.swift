import LocalStore
import Testing

@testable import SessionComponent

/// The app gives this team to each area to decide whose figures to load.
struct ViewerTeamTests {
    @Test func aManagersTeamIsTheOneTheyManage() {
        #expect(Viewer(name: "A", role: .engineeringManager(team: "Mobile")).team == "Mobile")
    }

    @Test func theHeadOfEngineeringHasNoSingleTeam() {
        #expect(Viewer(name: "A", role: .headOfEngineering(teamCount: 4)).team == nil)
        #expect(Viewer(name: "A", role: .headOfEngineering(teamCount: 1)).team == nil)
    }

    @Test(arguments: [("sam", "Payments"), ("ines", "Identity"), ("dev", "Mobile"), ("robin", "Data"), ("morgan", nil)] as [(String, String?)])
    func eachAccountSignsInToItsOwnTeam(id: String, team: String?) async throws {
        let assembler = SessionComponentAssembler(source: .local(try LocalDatabase()))
        #expect(try await assembler.signIn(accountID: id).team == team)
        #expect(try await assembler.getViewer()?.team == team)
    }

    /// Nil means every team, so a manager whose team is missing must not get nil.
    @Test func aManagerWithNoTeamRecordedIsNotGivenEveryTeam() async throws {
        let database = try LocalDatabase()
        let assembler = SessionComponentAssembler(source: .local(database))
        _ = try await assembler.listAccounts()
        try await database.execute("UPDATE accounts SET team = NULL WHERE id = 'dev'")
        #expect(try await assembler.signIn(accountID: "dev").team == "")
    }

    @Test func aHeadWithNoTeamCountRecordedHasNoTeams() async throws {
        let database = try LocalDatabase()
        let assembler = SessionComponentAssembler(source: .local(database))
        _ = try await assembler.listAccounts()
        try await database.execute("UPDATE accounts SET team_count = NULL WHERE id = 'morgan'")
        #expect(try await assembler.signIn(accountID: "morgan").role == .headOfEngineering(teamCount: 0))
    }
}
