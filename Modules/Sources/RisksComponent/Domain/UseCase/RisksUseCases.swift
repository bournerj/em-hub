import Foundation

/// Loads the Risks and decisions screen's data for the viewer. The audience
/// rules live here, not in the screen: the engineering manager sees their own
/// team's log; the Head of Engineering sees only what was shared or escalated.
public protocol LoadRisks: Sendable {
    func callAsFunction() async throws(RisksError) -> RisksOverview
}

struct LoadRisksUseCase: LoadRisks {
    let repository: any RisksRepository
    let audience: RisksAudience

    func callAsFunction() async throws(RisksError) -> RisksOverview {
        let allRisks: [Risk]
        let allDecisions: [Decision]
        do {
            allRisks = try await repository.risks()
            allDecisions = try await repository.decisions()
        } catch {
            throw .unavailable
        }

        let risks: [Risk]
        let decisions: [Decision]
        switch audience {
        case .engineeringManager(let team):
            risks = allRisks.filter { $0.teams.contains(team) }
            decisions = allDecisions.filter { $0.appliesToEveryTeam || $0.teams.contains(team) }
        case .headOfEngineering:
            risks = allRisks.filter { $0.sharing.reachesHeadOfEngineering }
            decisions = allDecisions.filter(\.isShared)
        }

        return RisksOverview(
            audience: audience,
            risks: risks.sorted { ($0.level, $1.review) > ($1.level, $0.review) },
            decisions: decisions.sorted { $0.decided > $1.decided }
        )
    }
}
