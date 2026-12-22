import Foundation
import Testing

@testable import SecurityComponent

private struct FakeRollupRepository: SecurityRollupRepository {
    var fails = false

    func rollup() async throws(SecurityRepositoryError) -> SecurityRollup {
        if fails { throw .unavailable }
        return SampleSecurityRollupData.rollup(now: .now)
    }
}

struct LoadSecurityRollupTests {
    @Test func totalsAreDerivedFromTheTeams() async throws {
        let rollup = try await LoadSecurityRollupUseCase(repository: FakeRollupRepository())()
        #expect(rollup.teams.map(\.team) == ["Data", "Identity", "Mobile", "Payments"])
        #expect(rollup.figures.first { $0.kind == .highVulnerabilities }?.measure == .count(7))
        #expect(rollup.figures.first { $0.kind == .pastFixDate }?.measure == .count(2))
        #expect(rollup.figures.first { $0.kind == .pastFixDate }?.note == .teams(["Mobile", "Payments"]))
    }

    @Test func teamsAreListedAlphabeticallyAndNeverRanked() async throws {
        let rollup = try await LoadSecurityRollupUseCase(repository: FakeRollupRepository())()
        #expect(rollup.teams.map(\.team) == rollup.teams.map(\.team).sorted())
    }

    @Test func mapsRepositoryErrors() async {
        let useCase = LoadSecurityRollupUseCase(repository: FakeRollupRepository(fails: true))
        await #expect(throws: SecurityError.unavailable) { try await useCase() }
    }
}

struct AuditEntryTests {
    @Test func dueWithinAMonthNeedsAttentionAndNoTeamsMeansEveryTeam() {
        let soon = AuditEntry(id: "a", title: "t", teams: [], due: .now, dueIn: .seconds(14 * 86400))
        let later = AuditEntry(id: "b", title: "t", teams: ["Payments"], due: .now, dueIn: .seconds(57 * 86400))
        #expect(soon.tone == .warn && soon.coversEveryTeam)
        #expect(later.tone == .neutral && !later.coversEveryTeam)
    }

    @Test func pastFixAndExpiringTones() {
        let team = TeamExposure(team: "t", high: 1, medium: 1, pastFixDate: 1, expiringIn30Days: 0)
        #expect(team.pastFixTone == .bad)
        #expect(team.expiringTone == .neutral)
    }
}

struct SecurityRollupFigureTests {
    private func figures(pastFixDate: Int, audits: [AuditEntry] = []) -> [SecurityRollupFigureKind: SecurityRollupFigure] {
        let team = TeamExposure(team: "Data", high: 1, medium: 1, pastFixDate: pastFixDate, expiringIn30Days: 0)
        let figures = SampleSecurityRollupData.figures(teams: [team], audits: audits, now: .distantPast)
        return Dictionary(uniqueKeysWithValues: figures.map { ($0.kind, $0) })
    }

    @Test func aMissedFixDateIsUrgentAndNoneIsGood() {
        #expect(figures(pastFixDate: 1)[.pastFixDate]?.tone == .bad)
        #expect(figures(pastFixDate: 0)[.pastFixDate]?.tone == .good)
    }

    @Test func theNextAuditIsTheAuditAndNotAReview() {
        let audits = SampleSecurityRollupData.rollup(now: .now).audits
        #expect(figures(pastFixDate: 0, audits: audits)[.nextAudit]?.measure == .date(audits.first { $0.id == "audit" }!.due))
    }

    @Test func somethingExpiringNeedsAttention() {
        #expect(TeamExposure(team: "t", high: 0, medium: 0, pastFixDate: 0, expiringIn30Days: 1).expiringTone == .warn)
    }
}
