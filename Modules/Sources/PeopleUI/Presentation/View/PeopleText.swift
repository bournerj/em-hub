import DesignSystem
import EMCore
import Foundation
import PeopleComponent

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
    /// "3 weeks", "5 days".
    var agoText: String {
        formatted(.units(allowed: [.weeks, .days, .hours], width: .wide, maximumUnitCount: 1))
    }

    /// "3 days".
    var waitText: String {
        formatted(.units(allowed: [.days, .hours, .minutes], width: .wide, maximumUnitCount: 1))
    }
}

extension Date {
    /// "21 Dec".
    var shortDateText: String { formatted(.dateTime.day().month(.abbreviated)) }
    /// "21 December".
    var longDateText: String { formatted(.dateTime.day().month(.wide)) }
    /// "Dec".
    var monthShortText: String { formatted(.dateTime.month(.abbreviated)) }
    /// "July".
    var monthText: String { formatted(.dateTime.month(.wide)) }
}

extension LeavePeriod {
    /// "22 to 31 Dec".
    var text: String {
        String(localized: PeopleStrings.dateRange(start.formatted(.dateTime.day()), end.shortDateText))
    }
}

extension PeopleMeasure {
    var text: String {
        switch self {
        case .count(let value): value.formatted()
        case .percent(let value): value.formatted(.percent.precision(.fractionLength(0)))
        case .months(let value): String(localized: PeopleStrings.valueMonths(value))
        case .days(let value): String(localized: PeopleStrings.valueDays(value))
        case .date(let date): date.shortDateText
        }
    }
}

extension PeopleMetricKind {
    var title: LocalizedStringResource {
        switch self {
        case .teamSize: PeopleStrings.metricTeamSize
        case .capacityNextSprint: PeopleStrings.metricCapacityNextSprint
        case .hiring: PeopleStrings.metricHiring
        case .reviewsDue: PeopleStrings.metricReviewsDue
        case .singlePointsOfKnowledge: PeopleStrings.metricSinglePointsOfKnowledge
        }
    }
}

extension PersonMetricKind {
    var title: LocalizedStringResource {
        switch self {
        case .inTheTeam: PeopleStrings.recordMetricInTheTeam
        case .probationReview: PeopleStrings.recordMetricProbationReview
        case .lastOneToOne: PeopleStrings.recordMetricLastOneToOne
        case .leaveLeft: PeopleStrings.recordMetricLeaveLeft
        }
    }
}

extension ReviewKind {
    var text: String {
        switch self {
        case .probation: String(localized: PeopleStrings.reviewProbation)
        }
    }
}

extension PeopleNote {
    var text: String {
        switch self {
        case .openRoles(let count): String(localized: PeopleStrings.noteOpenRoles(count))
        case .holiday(let name): String(localized: PeopleStrings.noteHoliday(name))
        case .atInterview: String(localized: PeopleStrings.noteAtInterview)
        case .review(let kind, let due): String(localized: PeopleStrings.noteReview(kind.text, due.shortDateText))
        case .knowledgeAreas(let areas): areas.formatted(.list(type: .and, width: .narrow))
        case .none: String(localized: PeopleStrings.noteNone)
        case .joined(let date): String(localized: PeopleStrings.noteJoined(date.monthText))
        case .writeUpNotStarted: String(localized: PeopleStrings.noteWriteUpNotStarted)
        case .writeUpStarted: String(localized: PeopleStrings.noteWriteUpStarted)
        case .ago(let duration): String(localized: PeopleStrings.noteAgo(duration.agoText))
        case .noLeaveBooked: String(localized: PeopleStrings.noteNoLeaveBooked)
        case .leaveBooked(let days): String(localized: PeopleStrings.noteLeaveBooked(days))
        }
    }
}

extension PersonSummary {
    var leaveText: String { leave?.text ?? String(localized: PeopleStrings.leaveNone) }
}

extension SuccessionRole {
    var successorText: String { successor ?? String(localized: PeopleStrings.successorNone) }

    var readyText: String {
        switch readiness {
        case .gap: String(localized: PeopleStrings.readyGap)
        case .ready(let months): String(localized: PeopleStrings.readyRange(months.lowerBound, months.upperBound))
        }
    }
}

extension HiringStageKind {
    var title: LocalizedStringResource {
        switch self {
        case .screening: PeopleStrings.stageScreening
        case .interview: PeopleStrings.stageInterview
        case .offer: PeopleStrings.stageOffer
        }
    }
}

extension GoalStatus {
    var text: String {
        switch self {
        case .due: String(localized: PeopleStrings.goalDue)
        case .onTrack: String(localized: PeopleStrings.goalOnTrack)
        case .notStarted: String(localized: PeopleStrings.goalNotStarted)
        case .done: String(localized: PeopleStrings.goalDone)
        }
    }
}

extension CurrentWork {
    var statusText: String {
        switch status {
        case .inProgress: String(localized: PeopleStrings.workInProgress)
        case .waiting(let age): String(localized: PeopleStrings.workWaiting(age.waitText))
        }
    }
}

extension OpenAction {
    var line: String {
        guard let due else { return title }
        return String(localized: PeopleStrings.actionLine(title, due.shortDateText))
    }
}

extension Person {
    var subtitle: String { String(localized: PeopleStrings.recordSubtitle(role, handle)) }

    var panelTitle: String { String(localized: PeopleStrings.panelTitle(firstName)) }

    var facts: [DSFact] {
        var facts = [DSFact(label: PeopleStrings.factSpecialism, value: specialism)]
        if !alsoKnows.isEmpty {
            facts.append(DSFact(label: PeopleStrings.factAlsoKnows, value: alsoKnows.formatted(.list(type: .and, width: .narrow))))
        }
        if let onCallFrom {
            facts.append(DSFact(label: PeopleStrings.factOnCall, value: String(localized: PeopleStrings.onCallFrom(onCallFrom.longDateText))))
        }
        facts.append(DSFact(label: PeopleStrings.factSuccession, value: successionText))
        return facts
    }

    private var successionText: String {
        switch succession {
        case .notNamed: String(localized: PeopleStrings.successionNotNamed)
        case .successor(let role): String(localized: PeopleStrings.successionSuccessor(role))
        }
    }
}

// MARK: Head of Engineering

extension PeopleRollupFigureKind {
    var title: LocalizedStringResource {
        switch self {
        case .engineers: PeopleStrings.metricEngineers
        case .capacityNextFortnight: PeopleStrings.metricCapacityNextFortnight
        case .candidatesInPipeline: PeopleStrings.metricCandidates
        case .successionGaps: PeopleStrings.metricSuccessionGaps
        }
    }
}

extension TeamPeople {
    var capacityText: String { capacity.formatted(.percent.precision(.fractionLength(0))) }
}

extension PeopleRollup {
    func value(for kind: PeopleRollupFigureKind) -> String {
        switch kind {
        case .engineers: engineers.formatted()
        case .capacityNextFortnight: capacity.formatted(.percent.precision(.fractionLength(0)))
        case .candidatesInPipeline: candidatesInPipeline.formatted()
        case .successionGaps: successionGaps.formatted()
        }
    }

    func note(for kind: PeopleRollupFigureKind) -> String {
        switch kind {
        case .engineers: String(localized: PeopleStrings.noteOpenRoles(openRoles))
        case .capacityNextFortnight: String(localized: PeopleStrings.noteCapacityTeams(teams.count))
        case .candidatesInPipeline: String(localized: PeopleStrings.noteAtOffer(candidatesAtOffer))
        case .successionGaps: String(localized: PeopleStrings.noteAcrossTeams(gaps.count))
        }
    }

    func tone(for kind: PeopleRollupFigureKind) -> Tone {
        switch kind {
        case .capacityNextFortnight: capacityTone
        case .successionGaps: successionGaps > 0 ? .bad : .good
        case .engineers, .candidatesInPipeline: .neutral
        }
    }
}
