import EMCore
import Foundation

public enum SecurityRollupFigureKind: String, CaseIterable, Sendable {
    case criticalVulnerabilities, highVulnerabilities, pastFixDate, nextAudit
}

/// The line under a rolled-up figure. The UI words each case.
public enum SecurityRollupNote: Hashable, Sendable {
    case noneOpen
    case downFrom(Int)
    /// The teams the figure comes from, in alphabetical order.
    case teams([String])
    /// The framework the audit is for, as named by the auditor.
    case framework(String)
}

public struct SecurityRollupFigure: Identifiable, Hashable, Sendable {
    public let kind: SecurityRollupFigureKind
    public let measure: SecurityMeasure
    public let note: SecurityRollupNote
    public let tone: Tone
    public var id: SecurityRollupFigureKind { kind }

    public init(kind: SecurityRollupFigureKind, measure: SecurityMeasure, note: SecurityRollupNote, tone: Tone) {
        self.kind = kind
        self.measure = measure
        self.note = note
        self.tone = tone
    }
}

public struct TeamExposure: Identifiable, Hashable, Sendable {
    public let team: String
    public let high: Int
    public let medium: Int
    public let pastFixDate: Int
    public let expiringIn30Days: Int
    public var id: String { team }

    public init(team: String, high: Int, medium: Int, pastFixDate: Int, expiringIn30Days: Int) {
        self.team = team
        self.high = high
        self.medium = medium
        self.pastFixDate = pastFixDate
        self.expiringIn30Days = expiringIn30Days
    }

    public var pastFixTone: Tone { pastFixDate > 0 ? .bad : .neutral }
    public var expiringTone: Tone { expiringIn30Days > 0 ? .warn : .neutral }
}

/// An audit, evidence pack or review that covers one or more teams.
public struct AuditEntry: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    /// The teams it covers; empty means every team.
    public let teams: [String]
    public let due: Date
    public let dueIn: Duration

    public init(id: String, title: String, teams: [String], due: Date, dueIn: Duration) {
        self.id = id
        self.title = title
        self.teams = teams
        self.due = due
        self.dueIn = dueIn
    }

    public var coversEveryTeam: Bool { teams.isEmpty }
    /// Due within a month needs attention.
    public var tone: Tone { dueIn < .seconds(30 * 86400) ? .warn : .neutral }
}

/// Security across teams, for the Head of Engineering.
public struct SecurityRollup: Hashable, Sendable {
    public let figures: [SecurityRollupFigure]
    /// Alphabetical, never ranked.
    public let teams: [TeamExposure]
    public let audits: [AuditEntry]

    public init(figures: [SecurityRollupFigure], teams: [TeamExposure], audits: [AuditEntry]) {
        self.figures = figures
        self.teams = teams
        self.audits = audits
    }
}
