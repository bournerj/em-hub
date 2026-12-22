import LocalStore
import Testing

@testable import GoalsComponent

struct GoalsDatabaseTests {
    @Test func theAppsAssemblerReadsTheDatabaseItIsGivenAndSaysWhenItCannot() async throws {
        let database = try LocalDatabase()
        let goals = GoalsComponentAssembler(source: .local(database, delay: .zero), audience: .headOfEngineering)
        _ = try await goals.loadGoals()
        #expect(try await !database.query("SELECT id FROM team_objectives").isEmpty)
        try await database.execute("DROP TABLE team_objectives")
        await #expect(throws: GoalsError.unavailable) { try await goals.loadGoals() }
    }

    @Test func objectivesWithNothingUnderThemAreStillListed() async throws {
        let database = try LocalDatabase()
        let repository = LocalGoalsRepository(database: database, delay: .zero)
        let before = try await repository.companyObjectives()
        try await database.execute("DELETE FROM key_results")
        let objectives = try await repository.companyObjectives().flatMap(\.teamObjectives)
        #expect(!objectives.isEmpty && objectives.allSatisfy { $0.keyResults.isEmpty })
        try await database.execute("DELETE FROM team_objectives")
        let after = try await repository.companyObjectives()
        #expect(after.map(\.id) == before.map(\.id))
        #expect(after.allSatisfy { $0.teamObjectives.isEmpty })
    }
}
