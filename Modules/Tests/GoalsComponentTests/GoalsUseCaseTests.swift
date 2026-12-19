import Foundation
import Testing

@testable import GoalsComponent

private struct FakeGoalsRepository: GoalsRepository {
    var fails = false
    var now = Date.now

    func period() -> GoalPeriod { GoalPeriod(year: 2026, quarter: 4) }

    func companyObjectives() async throws(GoalsRepositoryError) -> [CompanyObjective] {
        if fails { throw .unavailable }
        return SampleGoalsData.companyObjectives(now: now)
    }
}

/// 17 December 2026, midday.
private let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

struct LoadGoalsTests {
    private func load(_ audience: GoalsAudience, fails: Bool = false) async throws -> GoalsOverview {
        try await LoadGoalsUseCase(repository: FakeGoalsRepository(fails: fails, now: december17), audience: audience)()
    }

    @Test func managerSeesOnlyTheirTeamsObjectives() async throws {
        let overview = try await load(.engineeringManager(team: "Payments"))
        let objectives = overview.companyObjectives.flatMap(\.teamObjectives)
        #expect(objectives.map(\.id) == ["checkout", "cost", "knowledge"])
        #expect(objectives.allSatisfy { $0.team == "Payments" })
    }

    @Test func headOfEngineeringSeesEveryTeamUnderItsCompanyObjective() async throws {
        let overview = try await load(.headOfEngineering)
        #expect(overview.companyObjectives.count == 3)
        #expect(overview.companyObjectives.flatMap(\.teamObjectives).count == 6)
    }

    @Test func companyObjectivesWithNothingVisibleAreLeftOut() async throws {
        let overview = try await load(.engineeringManager(team: "Data"))
        #expect(overview.companyObjectives.map(\.id) == ["improve-margin"])
        let none = try await load(.engineeringManager(team: "Nobody"))
        #expect(none.companyObjectives.isEmpty)
    }

    @Test func carriesThePeriod() async throws {
        #expect(try await load(.headOfEngineering).period == GoalPeriod(year: 2026, quarter: 4))
    }

    @Test func mapsRepositoryErrors() async {
        await #expect(throws: GoalsError.unavailable) { try await load(.headOfEngineering, fails: true) }
    }
}

struct ObjectiveTests {
    @Test func overallProgressIsTheRoundedAverageOfTheTeamObjectives() {
        let overview = SampleGoalsData.companyObjectives(now: december17)
        #expect(overview.first { $0.id == "grow-payments" }?.overallProgress == 56)
        #expect(CompanyObjective(id: "x", title: "x", teamObjectives: []).overallProgress == 0)
    }

    @Test func statusesMapToTones() {
        #expect(ObjectiveStatus.onTrack.tone == .good)
        #expect(ObjectiveStatus.atRisk.tone == .warn)
        #expect(ObjectiveStatus.offTrack.tone == .bad)
    }

    @Test func datesFallInTheNextOccurrence() {
        let checkout = SampleGoalsData.companyObjectives(now: december17).first!.teamObjectives.first!
        guard case .date(let date) = checkout.keyResults.last!.value else { Issue.record("not a date"); return }
        #expect(Calendar.current.component(.year, from: date) == 2027)
    }
}
