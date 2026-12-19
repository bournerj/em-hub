import DesignSystem
import EMCore
import EngineeringComponent
import Foundation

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

private func number(_ value: Double) -> String {
    value.formatted(.number.precision(.fractionLength(0...1)))
}

extension Measure {
    /// "3.4 / wk". Without the unit, rates are just the number: "3.4".
    func text(withUnit: Bool = true) -> String {
        switch self {
        case .perWeek(let value):
            withUnit ? String(localized: EngineeringStrings.unitPerWeek(number(value))) : number(value)
        case .perDay(let value):
            withUnit ? String(localized: EngineeringStrings.unitPerDay(number(value))) : number(value)
        case .days(let value):
            String(localized: EngineeringStrings.unitDays(number(value)))
        case .minutes(let value):
            String(localized: EngineeringStrings.unitMinutes(value.formatted()))
        case .percent(let value):
            value.formatted(.percent.precision(.fractionLength(0)))
        case .score(let value):
            value.formatted()
        }
    }

    /// How a value reads inside a note, such as "Up from 3.1".
    var noteText: String {
        switch self {
        case .perWeek, .perDay: text(withUnit: false)
        default: text()
        }
    }
}

extension MetricKind {
    var title: LocalizedStringResource {
        switch self {
        case .diffsPerEngineer: EngineeringStrings.metricDiffsPerEngineer
        case .leadTime: EngineeringStrings.metricLeadTime
        case .deploymentFrequency: EngineeringStrings.metricDeploymentFrequency
        case .changeFailureRate: EngineeringStrings.metricChangeFailureRate
        case .recoveryTime: EngineeringStrings.metricRecoveryTime
        case .dxiSurvey: EngineeringStrings.metricDxiSurvey
        case .newCapabilityWork: EngineeringStrings.metricNewCapabilityWork
        }
    }
}

extension MetricNote {
    var text: String {
        switch self {
        case .raisedFrom(let measure): String(localized: EngineeringStrings.noteRaisedFrom(measure.noteText))
        case .loweredFrom(let measure): String(localized: EngineeringStrings.noteLoweredFrom(measure.noteText))
        case .levelWithLastMonth: String(localized: EngineeringStrings.noteLevel)
        case .raisedSince(let points, let quarter): String(localized: EngineeringStrings.noteRaisedSince(points, quarter))
        case .target(let measure): String(localized: EngineeringStrings.noteTarget(measure.noteText))
        }
    }
}

extension Duration {
    /// "3 days", "4 hours".
    var waitText: String {
        formatted(.units(allowed: [.days, .hours, .minutes], width: .wide, maximumUnitCount: 1))
    }
}

extension BuildStatus {
    var text: String {
        switch self {
        case .passing: String(localized: EngineeringStrings.buildPassing)
        case .failing: String(localized: EngineeringStrings.buildFailing)
        }
    }

    var tone: DSTone {
        switch self {
        case .passing: .good
        case .failing: .bad
        }
    }
}

extension PullRequest {
    var waitingTone: DSTone { isOverTarget ? .warn : .neutral }
}

extension ToolingSubject {
    var text: String {
        switch self {
        case .runtime(let name, let repository): String(localized: EngineeringStrings.toolingRuntime(name, repository))
        case .aiAssistantWeeklyActive: String(localized: EngineeringStrings.toolingAssistant)
        }
    }
}

extension ToolingStatus {
    var text: String {
        switch self {
        case .upgradeBy(let date): String(localized: EngineeringStrings.toolingUpgradeBy(date.formatted(.dateTime.month(.wide))))
        case .endOfLifeSoon: String(localized: EngineeringStrings.toolingEndOfLife)
        case .adoption(let count, let total): String(localized: EngineeringStrings.toolingAdoption(count, total))
        }
    }
}

extension HealthFinding {
    var item: String {
        switch self {
        case .runtimeUpgrade(let name, _): name
        case .vulnerability(let name, _): name
        case .knownBy: String(localized: EngineeringStrings.healthKnowledge)
        }
    }

    var status: String {
        switch self {
        case .runtimeUpgrade(_, let date): String(localized: EngineeringStrings.toolingUpgradeBy(date.formatted(.dateTime.month(.wide))))
        case .vulnerability(_, let duration): String(localized: EngineeringStrings.healthFixIn(duration.waitText))
        case .knownBy(let people): people.formatted(.list(type: .and, width: .narrow))
        }
    }
}

extension Date {
    /// The time if it was today, "Yesterday", or a short date.
    var dayOrTime: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(self) { return formatted(.dateTime.hour().minute()) }
        if calendar.isDateInYesterday(self) { return String(localized: EngineeringStrings.timeYesterday) }
        return String(localized: EngineeringStrings.timeEarlier(formatted(.dateTime.day().month(.abbreviated))))
    }
}

extension LoadFailure {
    var repositoryText: LocalizedStringResource {
        switch self {
        case .unavailable: EngineeringStrings.repositoryFailed
        case .notFound: EngineeringStrings.repositoryGone
        }
    }
}

// MARK: Head of Engineering

extension TeamMetric {
    /// "3.0 days (-0.2)". A change of nothing reads "(0)".
    var text: String {
        let change = change.formatted(.number.precision(.fractionLength(0...1)).sign(strategy: .always(includingZero: false)))
        return String(localized: EngineeringStrings.cellWithChange(measure.text(), change))
    }
}

extension TechDebtDeadline {
    var text: String {
        switch self {
        case .beforeMigrationEnds: String(localized: EngineeringStrings.deadlineBeforeMigration)
        case .by(let date): date.formatted(.dateTime.month(.wide))
        }
    }
}
