import EMCore
import Foundation

/// A number or date, kept as a value so the UI formats it for the user's
/// language and region.
public enum SecurityMeasure: Hashable, Sendable {
    case count(Int)
    case date(Date)
}

public enum SecurityMetricKind: String, CaseIterable, Sendable {
    case criticalVulnerabilities, highVulnerabilities, expiringIn30Days, accessReviewsDue, nextAudit
}

/// The line under a figure. The UI words each case in the user's language.
public enum SecurityNote: Hashable, Sendable {
    case noneOpen
    case pastFixDate(Int)
    /// How long until the first item expires.
    case nextIn(Duration)
    case dueBy(Date)
    /// The framework the audit is for, as named by the auditor, such as "PCI DSS".
    case framework(String)
}

public struct SecurityMetric: Identifiable, Hashable, Sendable {
    public let kind: SecurityMetricKind
    public let measure: SecurityMeasure
    public let note: SecurityNote
    public let tone: Tone
    public var id: SecurityMetricKind { kind }

    public init(kind: SecurityMetricKind, measure: SecurityMeasure, note: SecurityNote, tone: Tone) {
        self.kind = kind
        self.measure = measure
        self.note = note
        self.tone = tone
    }
}

public enum VulnerabilitySeverity: Int, Hashable, Sendable {
    case low, medium, high, critical
}

/// What fixes a vulnerability.
public enum FixPlan: Hashable, Sendable {
    case nextPatchVersion
    case nextMinorVersion
    case configurationChange
    case noFixYet
}

public struct Vulnerability: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let summary: String
    public let repository: String
    public let severity: VulnerabilitySeverity
    public let found: Date
    public let fixDue: Date
    /// How long ago it was found.
    public let age: Duration
    /// Time until the fix date. Negative once the fix date has passed.
    public let fixDueIn: Duration
    public let fixPlan: FixPlan
    public let owner: String
    /// What has happened so far, in the words of the source.
    public let progress: [String]

    public init(
        id: String, title: String, summary: String, repository: String, severity: VulnerabilitySeverity,
        found: Date, fixDue: Date, age: Duration, fixDueIn: Duration, fixPlan: FixPlan, owner: String, progress: [String]
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.repository = repository
        self.severity = severity
        self.found = found
        self.fixDue = fixDue
        self.age = age
        self.fixDueIn = fixDueIn
        self.fixPlan = fixPlan
        self.owner = owner
        self.progress = progress
    }

    public var isPastFixDate: Bool { fixDueIn < .zero }

    /// Past the fix date is urgent; within three days needs attention.
    public var fixTone: Tone {
        if isPastFixDate { .bad }
        else if fixDueIn < .seconds(3 * 86400) { .warn }
        else { .neutral }
    }
}

/// A certificate, domain or secret that will expire.
public struct ExpiringItem: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let owner: String
    public let expiresIn: Duration

    public init(id: String, name: String, owner: String, expiresIn: Duration) {
        self.id = id
        self.name = name
        self.owner = owner
        self.expiresIn = expiresIn
    }

    /// Under a week is urgent; anything else listed needs attention.
    public var tone: Tone { expiresIn < .seconds(7 * 86400) ? .bad : .warn }
}

/// An access review, evidence collection or audit with a date.
public struct ComplianceTask: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let due: Date
    public let dueIn: Duration

    public init(id: String, title: String, due: Date, dueIn: Duration) {
        self.id = id
        self.title = title
        self.due = due
        self.dueIn = dueIn
    }

    /// Due within a month needs attention.
    public var tone: Tone { dueIn < .seconds(30 * 86400) ? .warn : .neutral }
}

public struct SecurityOverview: Hashable, Sendable {
    public let metrics: [SecurityMetric]
    /// Oldest first.
    public let vulnerabilities: [Vulnerability]
    public let expiring: [ExpiringItem]
    public let tasks: [ComplianceTask]

    public init(metrics: [SecurityMetric], vulnerabilities: [Vulnerability], expiring: [ExpiringItem], tasks: [ComplianceTask]) {
        self.metrics = metrics
        self.vulnerabilities = vulnerabilities
        self.expiring = expiring
        self.tasks = tasks
    }
}

public enum SecurityError: Error, Equatable, Sendable {
    case unavailable
}
