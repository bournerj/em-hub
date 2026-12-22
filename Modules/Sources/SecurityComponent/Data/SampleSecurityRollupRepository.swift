import Foundation

/// Made-up cross-team data. It waits `delay` before each load.
struct SampleSecurityRollupRepository: SecurityRollupRepository {
    let delay: Duration
    let now: @Sendable () -> Date

    func rollup() async throws(SecurityRepositoryError) -> SecurityRollup {
        try? await Task.sleep(for: delay)
        return SampleSecurityRollupData.rollup(now: now())
    }
}

enum SampleSecurityRollupData {
    private static func inDays(_ n: Int, now: Date) -> Date {
        let calendar = Calendar.current
        return calendar.date(byAdding: .day, value: n, to: calendar.startOfDay(for: now)) ?? now
    }

    static func rollup(now: Date) -> SecurityRollup {
        let teams = [
            TeamExposure(team: "Data", high: 1, medium: 4, pastFixDate: 0, expiringIn30Days: 0),
            TeamExposure(team: "Identity", high: 1, medium: 6, pastFixDate: 0, expiringIn30Days: 1),
            TeamExposure(team: "Mobile", high: 2, medium: 5, pastFixDate: 1, expiringIn30Days: 0),
            TeamExposure(team: "Payments", high: 3, medium: 4, pastFixDate: 1, expiringIn30Days: 2),
        ]
        let audits = [
            AuditEntry(id: "access", title: "Production access reviews", teams: [], due: inDays(14, now: now), dueIn: .seconds(14 * 86400)),
            AuditEntry(id: "evidence", title: "PCI DSS evidence pack", teams: ["Identity", "Payments"],
                       due: inDays(57, now: now), dueIn: .seconds(57 * 86400)),
            AuditEntry(id: "audit", title: "PCI DSS audit", teams: ["Identity", "Payments"],
                       due: inDays(83, now: now), dueIn: .seconds(83 * 86400)),
        ]
        return SecurityRollup(figures: figures(teams: teams, audits: audits, now: now), teams: teams, audits: audits)
    }

    /// The headline figures, worked out from the lists.
    static func figures(teams: [TeamExposure], audits: [AuditEntry], now: Date) -> [SecurityRollupFigure] {
        let late = teams.filter { $0.pastFixDate > 0 }
        let nextAudit = audits.first { $0.id == "audit" }
        return [
            .init(kind: .criticalVulnerabilities, measure: .count(0), note: .noneOpen, tone: .good),
            .init(kind: .highVulnerabilities, measure: .count(teams.reduce(0) { $0 + $1.high }), note: .downFrom(11), tone: .good),
            .init(kind: .pastFixDate, measure: .count(late.reduce(0) { $0 + $1.pastFixDate }),
                  note: .teams(late.map(\.team)), tone: late.isEmpty ? .good : .bad),
            .init(kind: .nextAudit, measure: .date(nextAudit?.due ?? now), note: .framework("PCI DSS"), tone: .neutral),
        ]
    }
}
