import Foundation
import Testing

@testable import RisksComponent

private struct FakeRisksRepository: RisksRepository {
    var fails = false
    var now = Date.now

    func risks() async throws(RisksRepositoryError) -> [Risk] {
        if fails { throw .unavailable }
        return SampleRisksData.risks(now: now)
    }

    func decisions() async throws(RisksRepositoryError) -> [Decision] {
        if fails { throw .unavailable }
        return SampleRisksData.decisions(now: now)
    }

    func risk(id: String) async throws(RisksRepositoryError) -> Risk? {
        if fails { throw .unavailable }
        return SampleRisksData.risks(now: now).first { $0.id == id }
    }

    func setLevel(id: String, level: RiskLevel) async throws(RisksRepositoryError) { throw .unavailable }
    func addMitigation(id: String, step: String) async throws(RisksRepositoryError) { throw .unavailable }
    func acknowledge(id: String) async throws(RisksRepositoryError) { throw .unavailable }
}

/// 17 December 2026, midday.
private let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

struct LoadRisksTests {
    private func load(_ audience: RisksAudience, fails: Bool = false) async throws -> RisksOverview {
        try await LoadRisksUseCase(repository: FakeRisksRepository(fails: fails, now: december17), audience: audience)()
    }

    @Test func managerSeesTheirOwnTeamsRisksHighestFirst() async throws {
        let overview = try await load(.engineeringManager(team: "Payments"))
        #expect(overview.risks.map(\.id) == ["risk-ledger", "risk-passkey", "risk-postgres", "risk-holiday"])
        #expect(overview.risks.allSatisfy { $0.teams.contains("Payments") })
    }

    @Test func managerSeesSharedAndTeamOnlyRisks() async throws {
        let overview = try await load(.engineeringManager(team: "Payments"))
        #expect(overview.risks.contains { $0.sharing == .teamOnly })
    }

    @Test func managerSeesTheirDecisionsNewestFirstWithoutOtherTeams() async throws {
        let overview = try await load(.engineeringManager(team: "Payments"))
        #expect(overview.decisions.map(\.id) == ["dec-freeze", "dec-postgres", "dec-kanban"])
    }

    @Test func headOfEngineeringSeesOnlyWhatWasSharedOrEscalated() async throws {
        let overview = try await load(.headOfEngineering)
        #expect(overview.risks.map(\.id) == ["risk-ledger", "risk-passkey", "risk-identity-oncall"])
        #expect(overview.risks.allSatisfy { $0.sharing.reachesHeadOfEngineering })
        #expect(overview.decisions.map(\.id) == ["dec-freeze", "dec-postgres"])
    }

    @Test func teamOnlyEntriesNeverReachTheHeadOfEngineering() async throws {
        let overview = try await load(.headOfEngineering)
        let hidden: Set = ["risk-postgres", "risk-holiday", "risk-identity-vendor", "dec-kanban", "dec-identity-rota"]
        #expect(Set(overview.risks.map(\.id)).isDisjoint(with: hidden))
        #expect(Set(overview.decisions.map(\.id)).isDisjoint(with: hidden))
    }

    @Test func mapsRepositoryErrors() async {
        await #expect(throws: RisksError.unavailable) { try await load(.headOfEngineering, fails: true) }
    }
}

struct RiskTests {
    @Test func levelsMapToTones() {
        #expect(RiskLevel.high.tone == .bad)
        #expect(RiskLevel.medium.tone == .warn)
        #expect(RiskLevel.low.tone == .neutral)
    }

    @Test func reviewsAreInTheFutureAndAMissedOneNeedsAttention() {
        let risks = SampleRisksData.risks(now: december17)
        #expect(risks.allSatisfy { $0.reviewTone == .neutral })
        #expect(risks.first { $0.id == "risk-passkey" }?.reviewIn == .seconds(5 * 86400))
        let late = Risk(
            id: "r", title: "t", summary: "s", level: .low, owner: "o", teams: [], sharing: .teamOnly, raised: .now,
            review: .now, reviewIn: .seconds(-86400), service: nil, mitigation: [], acknowledged: nil
        )
        #expect(late.reviewTone == .warn)
    }

    @Test func datesFallInTheRightYear() {
        let ledger = SampleRisksData.risks(now: december17).first { $0.id == "risk-ledger" }!
        let calendar = Calendar.current
        #expect(calendar.component(.year, from: ledger.raised) == 2026)
        #expect(calendar.component(.year, from: ledger.review) == 2027)
        #expect(ledger.acknowledged != nil)
    }

    @Test func aDecisionWithNoTeamsAppliesToEveryTeam() {
        let decisions = SampleRisksData.decisions(now: december17)
        #expect(decisions.first { $0.id == "dec-freeze" }?.appliesToEveryTeam == true)
        #expect(decisions.first { $0.id == "dec-postgres" }?.appliesToEveryTeam == false)
    }
}
