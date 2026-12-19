import Foundation
import LocalStore
import Testing

@testable import RisksComponent

private let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

struct LocalRisksRepositoryTests {
    private func repository(_ database: LocalDatabase? = nil) throws -> LocalRisksRepository {
        LocalRisksRepository(database: try database ?? LocalDatabase(), delay: .zero, now: { december17 })
    }

    @Test func firstUseFillsTheDatabaseWithTheSampleLog() async throws {
        let repository = try repository()
        let risks = try await repository.risks()
        let decisions = try await repository.decisions()
        #expect(Set(risks.map(\.id)) == Set(SampleRisksData.risks(now: december17).map(\.id)))
        #expect(Set(decisions.map(\.id)) == Set(SampleRisksData.decisions(now: december17).map(\.id)))
    }

    @Test func aRiskSurvivesTheDatabaseIntact() async throws {
        let stored = try await repository().risks().first { $0.id == "risk-ledger" }
        let sample = SampleRisksData.risks(now: december17).first { $0.id == "risk-ledger" }
        #expect(stored == sample)
        #expect(stored?.mitigation == ["Pair a second engineer from January", "Write the ledger runbook"])
        #expect(stored?.teams == ["Payments"])
        #expect(stored?.sharing == .escalated)
        #expect(stored?.service == "ledger-service")
        #expect(stored?.acknowledged != nil)
    }

    @Test func optionalFieldsStayEmpty() async throws {
        let risk = try await repository().risks().first { $0.id == "risk-passkey" }
        #expect(risk?.service == nil)
        #expect(risk?.acknowledged == nil)
        #expect(risk?.teams == ["Payments", "Mobile"])
    }

    @Test func timeUntilReviewIsWorkedOutFromTheClock() async throws {
        let database = try LocalDatabase()
        let first = try repository(database)
        let before = try await first.risks().first { $0.id == "risk-holiday" }
        #expect(before?.reviewIn == .seconds(4 * 86400))
        #expect(before?.reviewTone == .neutral)

        // Four days later the review date has passed by a day, and the stored row hasn't changed.
        let later = LocalRisksRepository(
            database: database, delay: .zero, now: { Calendar.current.date(byAdding: .day, value: 5, to: december17)! }
        )
        let after = try await later.risks().first { $0.id == "risk-holiday" }
        #expect(after?.reviewIn == .seconds(-86400))
        #expect(after?.reviewTone == .warn)
    }

    @Test func aDecisionForEveryTeamHasNoTeams() async throws {
        let decisions = try await repository().decisions()
        let freeze = decisions.first { $0.id == "dec-freeze" }
        #expect(freeze?.appliesToEveryTeam == true)
        #expect(freeze?.isShared == true)
        #expect(decisions.first { $0.id == "dec-kanban" }?.isShared == false)
    }

    @Test func usingTheDatabaseAgainDoesNotAddDuplicates() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).risks()
        let again = try repository(database)
        #expect(try await again.risks().count == 6)
        #expect(try await again.decisions().count == 4)
    }

    @Test func reportsUnavailableWhenTheTablesCannotBeSetUp() async throws {
        let database = try LocalDatabase()
        try await database.execute("CREATE TABLE risks (id TEXT)")
        await #expect(throws: RisksRepositoryError.self) { try await self.repository(database).risks() }
        await #expect(throws: RisksRepositoryError.self) { try await self.repository(database).decisions() }
    }
}
