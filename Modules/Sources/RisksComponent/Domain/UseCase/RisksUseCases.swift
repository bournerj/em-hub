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

private func mapped(_ error: RisksRepositoryError) -> RisksError {
    switch error {
    case .unavailable: .unavailable
    case .notFound: .notFound
    }
}

/// Changes how serious a risk is. Only an engineering manager can, and only for
/// their own team's risks.
public protocol ChangeRiskLevel: Sendable {
    func callAsFunction(id: String, to level: RiskLevel) async throws(RisksError)
}

/// Adds a step to what is being done about a risk. Only an engineering manager
/// can, and only for their own team's risks. Empty text is refused.
public protocol AddRiskMitigation: Sendable {
    func callAsFunction(id: String, step: String) async throws(RisksError)
}

/// Records that the Head of Engineering has seen a shared or escalated risk.
/// Doing it again keeps the first date.
public protocol AcknowledgeRisk: Sendable {
    func callAsFunction(id: String) async throws(RisksError)
}

/// A risk the engineering manager may change: it affects their team.
private func ownRisk(
    _ id: String, audience: RisksAudience, repository: any RisksRepository
) async throws(RisksError) -> Risk {
    guard case .engineeringManager(let team) = audience else { throw .notAllowed }
    let risk: Risk?
    do { risk = try await repository.risk(id: id) } catch { throw mapped(error) }
    guard let risk, risk.teams.contains(team) else { throw .notFound }
    return risk
}

struct ChangeRiskLevelUseCase: ChangeRiskLevel {
    let repository: any RisksRepository
    let audience: RisksAudience

    func callAsFunction(id: String, to level: RiskLevel) async throws(RisksError) {
        _ = try await ownRisk(id, audience: audience, repository: repository)
        do { try await repository.setLevel(id: id, level: level) } catch { throw mapped(error) }
    }
}

struct AddRiskMitigationUseCase: AddRiskMitigation {
    let repository: any RisksRepository
    let audience: RisksAudience

    func callAsFunction(id: String, step: String) async throws(RisksError) {
        _ = try await ownRisk(id, audience: audience, repository: repository)
        let trimmed = step.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw .invalid }
        do { try await repository.addMitigation(id: id, step: trimmed) } catch { throw mapped(error) }
    }
}

struct AcknowledgeRiskUseCase: AcknowledgeRisk {
    let repository: any RisksRepository
    let audience: RisksAudience

    func callAsFunction(id: String) async throws(RisksError) {
        guard audience == .headOfEngineering else { throw .notAllowed }
        let risk: Risk?
        do { risk = try await repository.risk(id: id) } catch { throw mapped(error) }
        guard let risk, risk.sharing.reachesHeadOfEngineering else { throw .notFound }
        guard risk.acknowledged == nil else { return }
        do { try await repository.acknowledge(id: id) } catch { throw mapped(error) }
    }
}
