import Foundation
import LocalStore
import Testing

@testable import GoalsComponent

private let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

struct LocalGoalsRepositoryTests {
    private func repository(_ database: LocalDatabase? = nil) throws -> LocalGoalsRepository {
        LocalGoalsRepository(database: try database ?? LocalDatabase(), delay: .zero, now: { december17 })
    }

    @Test func firstUseFillsTheDatabaseWithTheSampleObjectives() async throws {
        let stored = try await repository().companyObjectives()
        #expect(stored == SampleGoalsData.companyObjectives(now: december17))
    }

    @Test func everyKindOfKeyResultValueSurvivesTheDatabase() async throws {
        let values = try await repository().companyObjectives().flatMap(\.teamObjectives).flatMap(\.keyResults).map(\.value)
        #expect(values.contains(.measure(240, .milliseconds)))
        #expect(values.contains(.measure(99.7, .percent)))
        #expect(values.contains(.measure(8, .perWeek)))
        #expect(values.contains(.currency(1.84, code: "GBP")))
        #expect(values.contains(.fraction(done: 11, of: 18)))
        #expect(values.contains(.done))
        #expect(values.contains(.notYet))
        #expect(values.contains { if case .date = $0 { true } else { false } })
    }

    @Test func keepsTheOrderOfObjectivesAndKeyResults() async throws {
        let companies = try await repository().companyObjectives()
        #expect(companies.map(\.id) == ["grow-payments", "improve-margin", "resilient"])
        #expect(companies[0].teamObjectives.map(\.id) == ["checkout", "passkey"])
        #expect(companies[0].teamObjectives[0].keyResults.map(\.id) == ["p95", "crash-free", "checkout-42"])
    }

    @Test func usingTheDatabaseAgainDoesNotAddDuplicates() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).companyObjectives()
        let second = try await repository(database).companyObjectives()
        #expect(second.count == 3)
        #expect(second.flatMap(\.teamObjectives).count == 6)
    }

    @Test func keepsChangesMadeToTheStoredObjectives() async throws {
        let database = try LocalDatabase()
        let first = try repository(database)
        _ = try await first.companyObjectives()
        try await database.execute("UPDATE team_objectives SET progress = 99 WHERE id = 'checkout'")
        let objectives = try await repository(database).companyObjectives().flatMap(\.teamObjectives)
        #expect(objectives.first { $0.id == "checkout" }?.progress == 99)
    }

    @Test func periodIsTheQuarterOfTheCurrentDate() throws {
        #expect(try repository().period() == GoalPeriod(year: 2026, quarter: 4))
    }

    @Test func reportsUnavailableWhenTheTablesCannotBeSetUp() async throws {
        let database = try LocalDatabase()
        try await database.execute("CREATE TABLE company_objectives (id TEXT)")
        await #expect(throws: GoalsRepositoryError.self) { try await self.repository(database).companyObjectives() }
    }
}
