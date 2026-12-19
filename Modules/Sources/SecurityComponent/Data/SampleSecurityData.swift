import EMCore
import Foundation

private extension Duration {
    static func days(_ n: Int) -> Duration { .seconds(n * 86400) }
}

enum SampleSecurityData {
    /// The next time a calendar date comes round, today included.
    private static func next(month: Int, day: Int, now: Date) -> Date {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: now)
        let year = calendar.component(.year, from: now)
        for candidate in [year, year + 1] {
            if let date = calendar.date(from: DateComponents(year: candidate, month: month, day: day)), date >= start {
                return date
            }
        }
        return start
    }

    private static func daysAgo(_ n: Int, now: Date) -> Date {
        Calendar.current.date(byAdding: .day, value: -n, to: Calendar.current.startOfDay(for: now)) ?? now
    }

    private static func inDays(_ n: Int, now: Date) -> Date { daysAgo(-n, now: now) }

    static func overview(now: Date) -> SecurityOverview {
        let vulnerabilities = vulnerabilities(now: now)
        let expiring = expiring()
        let tasks = tasks(now: now)
        let accessReviews = tasks.filter { $0.id == "access-database" }
        let audit = tasks.first { $0.id == "audit" }
        let high = vulnerabilities.filter { $0.severity == .high }
        let late = high.filter(\.isPastFixDate).count
        let critical = vulnerabilities.filter { $0.severity == .critical }.count
        let soonest = expiring.map(\.expiresIn).min()

        return SecurityOverview(
            metrics: [
                .init(kind: .criticalVulnerabilities, measure: .count(critical),
                      note: critical == 0 ? .noneOpen : .pastFixDate(vulnerabilities.filter { $0.severity == .critical && $0.isPastFixDate }.count),
                      tone: critical == 0 ? .good : .bad),
                .init(kind: .highVulnerabilities, measure: .count(high.count),
                      note: late == 0 ? .noneOpen : .pastFixDate(late),
                      tone: late > 0 ? .bad : .neutral),
                .init(kind: .expiringIn30Days, measure: .count(expiring.count),
                      note: soonest.map { .nextIn($0) } ?? .noneOpen,
                      tone: expiring.isEmpty ? .good : .warn),
                .init(kind: .accessReviewsDue, measure: .count(accessReviews.count),
                      note: accessReviews.first.map { .dueBy($0.due) } ?? .noneOpen, tone: .neutral),
                .init(kind: .nextAudit, measure: .date(audit?.due ?? now), note: .framework("PCI DSS"), tone: .neutral),
            ],
            vulnerabilities: vulnerabilities,
            expiring: expiring,
            tasks: tasks
        )
    }

    static func vulnerabilities(now: Date) -> [Vulnerability] {
        [
            Vulnerability(
                id: "vuln-smuggling", title: "Request smuggling in HTTP library",
                summary: "A crafted request could reach another user's session. A patched version is available.",
                repository: "payments-api", severity: .high,
                found: daysAgo(34, now: now), fixDue: daysAgo(4, now: now), age: .days(34), fixDueIn: .days(-4),
                fixPlan: .nextMinorVersion, owner: "Tom B.",
                progress: ["Upgrade pull request open", "Waiting on integration tests"]
            ),
            Vulnerability(
                id: "vuln-prototype", title: "Prototype pollution in form package",
                summary: "Specially shaped form data can change how the checkout page behaves for other visitors.",
                repository: "checkout-web", severity: .high,
                found: daysAgo(12, now: now), fixDue: inDays(2, now: now), age: .days(12), fixDueIn: .days(2),
                fixPlan: .nextPatchVersion, owner: "Leo M.",
                progress: ["Patched version released", "Upgrade scheduled for tomorrow"]
            ),
            Vulnerability(
                id: "vuln-tls", title: "Outdated TLS setting",
                summary: "The service still accepts an older version of TLS that is no longer considered safe.",
                repository: "ledger-service", severity: .high,
                found: daysAgo(6, now: now), fixDue: inDays(8, now: now), age: .days(6), fixDueIn: .days(8),
                fixPlan: .configurationChange, owner: "Aisha K.",
                progress: ["Change drafted"]
            ),
            Vulnerability(
                id: "vuln-errors", title: "Verbose error messages",
                summary: "Error responses include internal details that could help someone probing the service.",
                repository: "payments-api", severity: .medium,
                found: daysAgo(20, now: now), fixDue: inDays(40, now: now), age: .days(20), fixDueIn: .days(40),
                fixPlan: .nextMinorVersion, owner: "Priya N.",
                progress: []
            ),
        ]
    }

    static func expiring() -> [ExpiringItem] {
        [
            ExpiringItem(id: "cert-payments", name: "api.payments certificate", owner: "Tom B.", expiresIn: .days(3)),
            ExpiringItem(id: "key-provider", name: "Payment provider API key", owner: "Aisha K.", expiresIn: .days(24)),
        ]
    }

    static func tasks(now: Date) -> [ComplianceTask] {
        func task(_ id: String, _ title: String, month: Int, day: Int) -> ComplianceTask {
            let due = next(month: month, day: day, now: now)
            let days = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: now), to: due).day ?? 0
            return ComplianceTask(id: id, title: title, due: due, dueIn: .days(days))
        }
        return [
            task("access-database", "Production database access", month: 12, day: 31),
            task("evidence", "PCI DSS evidence pack", month: 2, day: 12),
            task("audit", "PCI DSS audit", month: 3, day: 9),
        ]
    }
}
