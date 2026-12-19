import Foundation

enum GoalsRepositoryError: Error, Sendable {
    case unavailable
}

/// Where objectives come from. It returns every team's; the use case decides
/// what each audience may see.
protocol GoalsRepository: Sendable {
    func period() -> GoalPeriod
    func companyObjectives() async throws(GoalsRepositoryError) -> [CompanyObjective]
}
