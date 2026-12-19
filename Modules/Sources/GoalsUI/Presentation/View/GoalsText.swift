import DesignSystem
import EMCore
import Foundation
import GoalsComponent

// Turns domain values into text for the screen, in the user's language.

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

extension Date {
    /// "6 January".
    var longDateText: String { formatted(.dateTime.day().month(.wide)) }
}

extension GoalPeriod {
    /// "Q4 2026".
    var text: String {
        String(localized: GoalsStrings.quarter(quarter, String(year)))
    }
}

extension Int {
    /// "72%" from 72.
    var percentText: String { (Double(self) / 100).formatted(.percent.precision(.fractionLength(0))) }
}

extension ObjectiveStatus {
    var text: String {
        switch self {
        case .onTrack: String(localized: GoalsStrings.statusOnTrack)
        case .atRisk: String(localized: GoalsStrings.statusAtRisk)
        case .offTrack: String(localized: GoalsStrings.statusOffTrack)
        }
    }
}

extension KeyResultValue {
    var text: String {
        switch self {
        case .measure(let value, .milliseconds):
            Measurement(value: value, unit: UnitDuration.milliseconds).formatted(.measurement(width: .abbreviated, usage: .asProvided))
        case .measure(let value, .percent):
            (value / 100).formatted(.percent.precision(.fractionLength(0...1)))
        case .measure(let value, .perWeek):
            String(localized: GoalsStrings.valuePerWeek(value.formatted()))
        case .currency(let amount, let code): amount.formatted(.currency(code: code))
        case .date(let date): date.longDateText
        case .fraction(let done, let total): String(localized: GoalsStrings.valueFraction(done, total))
        case .done: String(localized: GoalsStrings.valueDone)
        case .notYet: String(localized: GoalsStrings.valueNotYet)
        }
    }
}

extension TeamObjective {
    /// "72% · On track".
    var statusLine: String { String(localized: GoalsStrings.statusLine(progress.percentText, status.text)) }

    var keyResultFacts: [DSFact] {
        keyResults.map { DSFact(label: $0.title, value: $0.value.text) }
    }
}
