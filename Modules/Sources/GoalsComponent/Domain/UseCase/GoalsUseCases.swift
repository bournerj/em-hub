import Foundation

/// Loads the Goals screen's data for the viewer: the engineering manager's own
/// team's objectives, or every team's for the Head of Engineering.
public protocol LoadGoals: Sendable {
    func callAsFunction() async throws(GoalsError) -> GoalsOverview
}

struct LoadGoalsUseCase: LoadGoals {
    let repository: any GoalsRepository
    let audience: GoalsAudience

    func callAsFunction() async throws(GoalsError) -> GoalsOverview {
        let all: [CompanyObjective]
        do { all = try await repository.companyObjectives() } catch { throw .unavailable }

        let visible: [CompanyObjective] = all.compactMap { company in
            let objectives: [TeamObjective] = switch audience {
            case .engineeringManager(let team): company.teamObjectives.filter { $0.team == team }
            case .headOfEngineering: company.teamObjectives
            }
            return objectives.isEmpty ? nil : CompanyObjective(id: company.id, title: company.title, teamObjectives: objectives)
        }
        return GoalsOverview(audience: audience, period: repository.period(), companyObjectives: visible)
    }
}
