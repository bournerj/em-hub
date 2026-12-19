import ActionsComponent
import DesignSystem
import EMCore
import Foundation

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

extension Duration {
    /// "3 days".
    var waitText: String {
        formatted(.units(allowed: [.days, .hours, .minutes], width: .wide, maximumUnitCount: 1))
    }
}

extension ActionGroup {
    var title: LocalizedStringResource {
        switch self {
        case .today: ActionsStrings.groupToday
        case .thisWeek: ActionsStrings.groupThisWeek
        case .later: ActionsStrings.groupLater
        }
    }
}

extension ActionSource {
    var text: String {
        switch self {
        case .escalation: String(localized: ActionsStrings.sourceEscalation)
        case .area(.engineering): String(localized: ActionsStrings.sourceEngineering)
        case .area(.delivery): String(localized: ActionsStrings.sourceDelivery)
        case .area(.service): String(localized: ActionsStrings.sourceService)
        case .area(.security): String(localized: ActionsStrings.sourceSecurity)
        case .area(.finance): String(localized: ActionsStrings.sourceFinance)
        case .area(.people): String(localized: ActionsStrings.sourcePeople)
        case .area(.goals): String(localized: ActionsStrings.sourceGoals)
        case .area(.risks): String(localized: ActionsStrings.sourceRisks)
        }
    }
}

extension OpenAction {
    /// "Today", "2 days late" or "21 Dec".
    var dueText: String {
        if isDueToday { String(localized: ActionsStrings.dueToday) }
        else if isOverdue { String(localized: ActionsStrings.dueOverdue((.zero - dueIn).waitText)) }
        else { due.formatted(.dateTime.day().month(.abbreviated)) }
    }

    var completeLabel: String { String(localized: ActionsStrings.completeLabel(title)) }
}

extension DoneAction {
    /// "21 Dec".
    var completedText: String { completed.formatted(.dateTime.day().month(.abbreviated)) }

    var reopenLabel: String { String(localized: ActionsStrings.reopenLabel(title)) }
}
