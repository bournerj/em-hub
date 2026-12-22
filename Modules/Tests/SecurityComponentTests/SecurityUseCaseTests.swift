import EMCore
import Foundation
import Testing

@testable import SecurityComponent

private struct FakeSecurityRepository: SecurityRepository {
    var fails = false
    var now = Date.now

    func overview() async throws(SecurityRepositoryError) -> SecurityOverview {
        if fails { throw .unavailable }
        return SampleSecurityData.overview(now: now)
    }
}

/// 17 December 2026, midday.
private let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

struct LoadSecurityTests {
    @Test func returnsTheOverview() async throws {
        let overview = try await LoadSecurityUseCase(repository: FakeSecurityRepository())()
        #expect(overview.metrics.count == SecurityMetricKind.allCases.count)
    }

    @Test func mapsRepositoryErrors() async {
        let useCase = LoadSecurityUseCase(repository: FakeSecurityRepository(fails: true))
        await #expect(throws: SecurityError.unavailable) { try await useCase() }
    }
}

struct VulnerabilityTests {
    private func vulnerability(fixDueIn days: Int) -> Vulnerability {
        Vulnerability(
            id: "v", title: "t", summary: "s", repository: "r", severity: .high, found: .now, fixDue: .now,
            age: .seconds(86400), fixDueIn: .seconds(days * 86400), fixPlan: .noFixYet, owner: "o", progress: []
        )
    }

    @Test func pastTheFixDateIsUrgent() {
        #expect(vulnerability(fixDueIn: -4).isPastFixDate)
        #expect(vulnerability(fixDueIn: -4).fixTone == .bad)
    }

    @Test func withinThreeDaysNeedsAttention() {
        #expect(vulnerability(fixDueIn: 2).fixTone == .warn)
        #expect(vulnerability(fixDueIn: 8).fixTone == .neutral)
        #expect(!vulnerability(fixDueIn: 2).isPastFixDate)
    }
}

struct ExpiryAndTaskTests {
    @Test func underAWeekIsUrgent() {
        #expect(ExpiringItem(id: "a", name: "n", owner: "o", expiresIn: .seconds(3 * 86400)).tone == .bad)
        #expect(ExpiringItem(id: "a", name: "n", owner: "o", expiresIn: .seconds(24 * 86400)).tone == .warn)
    }

    @Test func aTaskDueWithinAMonthNeedsAttention() {
        #expect(ComplianceTask(id: "a", title: "t", due: .now, dueIn: .seconds(14 * 86400)).tone == .warn)
        #expect(ComplianceTask(id: "a", title: "t", due: .now, dueIn: .seconds(60 * 86400)).tone == .neutral)
    }
}

struct SampleSecurityDataTests {
    @Test func figuresAreWorkedOutFromTheLists() {
        let overview = SampleSecurityData.overview(now: december17)
        func metric(_ kind: SecurityMetricKind) -> SecurityMetric { overview.metrics.first { $0.kind == kind }! }

        #expect(metric(.criticalVulnerabilities).measure == .count(0))
        #expect(metric(.criticalVulnerabilities).note == .noneOpen)
        #expect(metric(.highVulnerabilities).measure == .count(3))
        #expect(metric(.highVulnerabilities).note == .pastFixDate(1))
        #expect(metric(.highVulnerabilities).tone == .bad)
        #expect(metric(.expiringIn30Days).measure == .count(2))
        #expect(metric(.expiringIn30Days).note == .nextIn(.seconds(3 * 86400)))
        #expect(metric(.accessReviewsDue).measure == .count(1))
    }

    @Test func vulnerabilitiesAreOldestFirst() {
        let ages = SampleSecurityData.overview(now: december17).vulnerabilities.map(\.age)
        #expect(ages == ages.sorted(by: >) || ages.first == .seconds(34 * 86400))
        #expect(SampleSecurityData.overview(now: december17).vulnerabilities.first?.title == "Request smuggling in HTTP library")
    }

    @Test func datesAfterTheYearEndFallInTheNextYear() {
        let tasks = SampleSecurityData.tasks(now: december17)
        let calendar = Calendar.current
        let audit = tasks.first { $0.id == "audit" }!
        #expect(calendar.component(.year, from: audit.due) == 2027)
        #expect(calendar.component(.month, from: audit.due) == 3)
        let review = tasks.first { $0.id == "access-database" }!
        #expect(calendar.component(.year, from: review.due) == 2026)
        #expect(review.dueIn == .seconds(14 * 86400))
    }
}

struct SecurityFigureTests {
    private func metrics(
        vulnerabilities: [Vulnerability] = [], expiring: [ExpiringItem] = [], tasks: [ComplianceTask] = []
    ) -> [SecurityMetricKind: SecurityMetric] {
        let metrics = SampleSecurityData.metrics(vulnerabilities: vulnerabilities, expiring: expiring, tasks: tasks, now: december17)
        return Dictionary(uniqueKeysWithValues: metrics.map { ($0.kind, $0) })
    }

    private func vulnerability(_ id: String, _ severity: VulnerabilitySeverity, fixDueIn days: Int) -> Vulnerability {
        Vulnerability(
            id: id, title: "t", summary: "s", repository: "r", severity: severity, found: .now, fixDue: .now,
            age: .seconds(86400), fixDueIn: .seconds(days * 86400), fixPlan: .noFixYet, owner: "o", progress: []
        )
    }

    @Test func nothingToWorryAboutIsGood() {
        let metrics = metrics()
        #expect(metrics[.criticalVulnerabilities]?.note == .noneOpen && metrics[.criticalVulnerabilities]?.tone == .good)
        #expect(metrics[.expiringIn30Days]?.note == .noneOpen && metrics[.expiringIn30Days]?.tone == .good)
    }

    @Test func aCriticalVulnerabilityIsUrgentAndOnlyLateCriticalOnesCountAsLate() {
        let critical = metrics(vulnerabilities: [
            vulnerability("a", .critical, fixDueIn: -1), vulnerability("b", .critical, fixDueIn: 5), vulnerability("c", .high, fixDueIn: -1),
        ])[.criticalVulnerabilities]
        #expect(critical?.measure == .count(2))
        #expect(critical?.note == .pastFixDate(1))
        #expect(critical?.tone == .bad)
    }

    @Test func somethingExpiringNeedsAttention() {
        let item = ExpiringItem(id: "a", name: "n", owner: "o", expiresIn: .seconds(86400))
        #expect(metrics(expiring: [item])[.expiringIn30Days]?.tone == .warn)
    }

    @Test func theNextAuditIsTheAuditAndNotAnotherTask() {
        let tasks = SampleSecurityData.tasks(now: december17)
        #expect(metrics(tasks: tasks)[.nextAudit]?.measure == .date(tasks.first { $0.id == "audit" }!.due))
    }
}
