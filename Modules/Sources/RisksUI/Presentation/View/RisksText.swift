import DesignSystem
import EMCore
import Foundation
import RisksComponent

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
    /// "9 Mar".
    var shortDateText: String { formatted(.dateTime.day().month(.abbreviated)) }
    /// "13 December".
    var longDateText: String { formatted(.dateTime.day().month(.wide)) }
}

extension RiskLevel {
    var text: String {
        switch self {
        case .high: String(localized: RisksStrings.levelHigh)
        case .medium: String(localized: RisksStrings.levelMedium)
        case .low: String(localized: RisksStrings.levelLow)
        }
    }
}

extension RiskSharing {
    var text: String {
        switch self {
        case .escalated: String(localized: RisksStrings.sharingEscalated)
        case .shared: String(localized: RisksStrings.sharingShared)
        case .teamOnly: String(localized: RisksStrings.sharingNo)
        }
    }
}

extension Array where Element == String {
    /// "Payments and Mobile".
    var teamsText: String { formatted(.list(type: .and)) }
}

extension Risk {
    var reviewText: String { review.shortDateText }
    var teamsText: String { teams.teamsText }

    var eyebrow: String {
        sharing == .teamOnly
            ? String(localized: RisksStrings.panelEyebrow(level.text))
            : String(localized: RisksStrings.panelEyebrowShared(level.text, sharing.text))
    }

    /// What is being done, then when the Head of Engineering acknowledged it.
    var mitigationLines: [String] {
        mitigation + (acknowledged.map { [String(localized: RisksStrings.acknowledged($0.longDateText))] } ?? [])
    }

    var facts: [DSFact] {
        var facts = [
            DSFact(label: RisksStrings.factOwner, value: owner),
            DSFact(label: RisksStrings.factRaised, value: raised.longDateText),
            DSFact(label: RisksStrings.factReview, value: review.longDateText),
        ]
        if let service { facts.append(DSFact(label: RisksStrings.factService, value: service)) }
        return facts
    }
}

extension Decision {
    var dateText: String { decided.shortDateText }

    var teamsText: String {
        appliesToEveryTeam ? String(localized: RisksStrings.teamsAll) : teams.teamsText
    }
}
