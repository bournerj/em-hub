import DesignSystem
import EMCore
import Foundation
import SecurityComponent

// Turns domain values into text for the screen, in the user's language.
// Numbers, durations and dates use Foundation's format styles, so they follow
// the user's region.

extension Tone {
    var designTone: DSTone {
        switch self {
        case .neutral: .neutral
        case .good: .good
        case .warn: .warn
        case .bad: .bad
        }
    }
}

extension Duration {
    /// "3 days", "5 hours".
    var waitText: String {
        formatted(.units(allowed: [.days, .hours, .minutes], width: .wide, maximumUnitCount: 1))
    }
}

extension Date {
    /// "9 Mar".
    var shortDateText: String { formatted(.dateTime.day().month(.abbreviated)) }
    /// "13 December".
    var longDateText: String { formatted(.dateTime.day().month(.wide)) }
}

extension SecurityMeasure {
    var text: String {
        switch self {
        case .count(let value): value.formatted()
        case .date(let date): date.shortDateText
        }
    }
}

extension SecurityMetricKind {
    var title: LocalizedStringResource {
        switch self {
        case .criticalVulnerabilities: SecurityStrings.metricCriticalVulnerabilities
        case .highVulnerabilities: SecurityStrings.metricHighVulnerabilities
        case .expiringIn30Days: SecurityStrings.metricExpiringIn30Days
        case .accessReviewsDue: SecurityStrings.metricAccessReviewsDue
        case .nextAudit: SecurityStrings.metricNextAudit
        }
    }
}

extension SecurityNote {
    var text: String {
        switch self {
        case .noneOpen: String(localized: SecurityStrings.noteNoneOpen)
        case .pastFixDate(let count): String(localized: SecurityStrings.notePastFixDate(count))
        case .nextIn(let duration): String(localized: SecurityStrings.noteNextIn(duration.waitText))
        case .dueBy(let date): String(localized: SecurityStrings.noteDueBy(date.longDateText))
        case .framework(let name): name
        }
    }
}

extension VulnerabilitySeverity {
    var text: String {
        switch self {
        case .critical: String(localized: SecurityStrings.severityCritical)
        case .high: String(localized: SecurityStrings.severityHigh)
        case .medium: String(localized: SecurityStrings.severityMedium)
        case .low: String(localized: SecurityStrings.severityLow)
        }
    }
}

extension FixPlan {
    var text: String {
        switch self {
        case .nextPatchVersion: String(localized: SecurityStrings.fixNextPatch)
        case .nextMinorVersion: String(localized: SecurityStrings.fixNextMinor)
        case .configurationChange: String(localized: SecurityStrings.fixConfiguration)
        case .noFixYet: String(localized: SecurityStrings.fixNone)
        }
    }
}

extension Vulnerability {
    var ageText: String { age.waitText }

    /// "4 days late" or "In 2 days".
    var fixDueText: String {
        isPastFixDate
            ? String(localized: SecurityStrings.fixLate((.zero - fixDueIn).waitText))
            : String(localized: SecurityStrings.fixIn(fixDueIn.waitText))
    }

    var eyebrow: String { String(localized: SecurityStrings.panelEyebrow(severity.text, fixDueText)) }

    var facts: [DSFact] {
        [
            DSFact(label: SecurityStrings.factRepository, value: repository),
            DSFact(label: SecurityStrings.factFound, value: found.longDateText),
            DSFact(label: SecurityStrings.factFixDue, value: fixDue.longDateText),
            DSFact(label: SecurityStrings.factFixedIn, value: fixPlan.text),
            DSFact(label: SecurityStrings.factOwner, value: owner),
        ]
    }
}

extension ExpiringItem {
    var expiresText: String { expiresIn.waitText }
}

extension ComplianceTask {
    var dueText: String { due.shortDateText }
}

// MARK: Head of Engineering

extension SecurityRollupFigureKind {
    var title: LocalizedStringResource {
        switch self {
        case .criticalVulnerabilities: SecurityStrings.metricCriticalVulnerabilities
        case .highVulnerabilities: SecurityStrings.metricHighVulnerabilities
        case .pastFixDate: SecurityStrings.metricPastFixDate
        case .nextAudit: SecurityStrings.metricNextAudit
        }
    }
}

extension SecurityRollupNote {
    var text: String {
        switch self {
        case .noneOpen: String(localized: SecurityStrings.noteNoneOpen)
        case .downFrom(let count): String(localized: SecurityStrings.noteDownFrom(count))
        case .teams(let teams): teams.formatted(.list(type: .and))
        case .framework(let name): name
        }
    }
}

extension AuditEntry {
    var teamsText: String {
        coversEveryTeam ? String(localized: SecurityStrings.teamsAll) : teams.formatted(.list(type: .and))
    }
}
