import Foundation

/// Made-up data standing in for the objectives tool until it is connected. It
/// waits `delay` before each load.
struct SampleGoalsRepository: GoalsRepository {
    let delay: Duration
    let now: @Sendable () -> Date

    func period() -> GoalPeriod {
        let components = Calendar.current.dateComponents([.year, .month], from: now())
        return GoalPeriod(year: components.year ?? 0, quarter: ((components.month ?? 1) - 1) / 3 + 1)
    }

    func companyObjectives() async throws(GoalsRepositoryError) -> [CompanyObjective] {
        try? await Task.sleep(for: delay)
        return SampleGoalsData.companyObjectives(now: now())
    }
}
