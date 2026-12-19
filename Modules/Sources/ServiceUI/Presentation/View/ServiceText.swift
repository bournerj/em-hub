import DesignSystem
import EMCore
import Foundation
import ServiceComponent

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

extension ServiceMeasure {
    var text: String {
        switch self {
        case .percent(let value, let decimals):
            value.formatted(.percent.precision(.fractionLength(decimals)))
        case .milliseconds(let value):
            String(localized: ServiceStrings.unitMilliseconds(value.formatted()))
        case .minutes(let value):
            String(localized: ServiceStrings.unitMinutes(value.formatted()))
        case .rating(let value):
            value.formatted(.number.precision(.fractionLength(1)))
        case .count(let value):
            value.formatted()
        }
    }
}

extension ServiceMetricKind {
    var title: LocalizedStringResource {
        switch self {
        case .ticketsWithinSla: ServiceStrings.metricTicketsWithinSla
        case .crashFreeSessions: ServiceStrings.metricCrashFreeSessions
        case .apiResponseP95: ServiceStrings.metricApiResponseP95
        case .webUptime: ServiceStrings.metricWebUptime
        case .errorBudgetLeft: ServiceStrings.metricErrorBudgetLeft
        case .appStoreRating: ServiceStrings.metricAppStoreRating
        }
    }
}

extension ServiceNote {
    var text: String {
        switch self {
        case .target(let measure): String(localized: ServiceStrings.noteTarget(measure.text))
        case .loweredFrom(let measure): String(localized: ServiceStrings.noteLoweredFrom(measure.text))
        case .mobileLevel: String(localized: ServiceStrings.noteMobileLevel)
        case .service(let name): name
        case .newReviews(let count): String(localized: ServiceStrings.noteNewReviews(count))
        }
    }
}

extension Duration {
    /// "3 hours", "2 days".
    var waitText: String {
        formatted(.units(allowed: [.days, .hours, .minutes], width: .wide, maximumUnitCount: 1))
    }
}

extension Date {
    /// "14:02".
    var timeText: String { formatted(.dateTime.hour().minute()) }
    /// "3 Dec".
    var shortDateText: String { formatted(.dateTime.day().month(.abbreviated)) }

    /// "Today, 09:10", or "3 Dec, 09:10".
    var dayAndTimeText: String {
        Calendar.current.isDateInToday(self)
            ? String(localized: ServiceStrings.timeToday(timeText))
            : String(localized: ServiceStrings.timeOnDay(shortDateText, timeText))
    }
}

extension SupportTicket {
    var line: String { String(localized: ServiceStrings.ticketLine(key, title)) }
    var priorityText: String { String(localized: ServiceStrings.priority(priority)) }
    var ownerText: String {
        switch owner {
        case .person(let name): name
        case .unassigned: String(localized: ServiceStrings.ownerUnassigned)
        }
    }
    var eyebrow: String { String(localized: ServiceStrings.panelEyebrow(priorityText, slaLeft.waitText)) }

    var facts: [DSFact] {
        [
            DSFact(label: ServiceStrings.factTicket, value: key),
            DSFact(label: ServiceStrings.factRaised, value: raised.dayAndTimeText),
            DSFact(label: ServiceStrings.factResolveBy, value: resolveBy.timeText),
            DSFact(label: ServiceStrings.factOwner, value: ownerText),
            DSFact(label: ServiceStrings.factService, value: service),
        ]
    }
}

extension ActivityEntry {
    var line: String { String(localized: ServiceStrings.activityLine(time.timeText, text)) }
}

extension IncidentSummary {
    var line: String { String(localized: ServiceStrings.incidentLine(title, date.shortDateText)) }
    var severityText: String { String(localized: ServiceStrings.severity(severity)) }
}

extension OnCallShift {
    var whenText: String {
        switch start {
        case .thisWeek: String(localized: ServiceStrings.shiftThisWeek)
        case .from(let date): String(localized: ServiceStrings.shiftFrom(date.formatted(.dateTime.day().month(.wide))))
        }
    }
}

extension LinkedWork {
    var text: String {
        switch self {
        case .risk(let text): String(localized: ServiceStrings.linkedRisk(text))
        case .work(let key, let title, let isDone):
            String(localized: isDone ? ServiceStrings.linkedWorkDone(key, title) : ServiceStrings.linkedWork(key, title))
        }
    }
}

extension IncidentDetail {
    var severityText: String { String(localized: ServiceStrings.severity(severity)) }
}

extension LoadFailure {
    var incidentText: LocalizedStringResource {
        switch self {
        case .unavailable: ServiceStrings.incidentFailed
        case .notFound: ServiceStrings.incidentGone
        }
    }
}

// MARK: Head of Engineering

extension ServiceRollupFigureKind {
    var title: LocalizedStringResource {
        switch self {
        case .ticketsWithinSla: ServiceStrings.metricTicketsWithinSla
        case .majorIncidents: ServiceStrings.metricMajorIncidents
        case .webUptime: ServiceStrings.metricWebUptime
        case .crashFreeSessions: ServiceStrings.metricCrashFreeSessions
        }
    }
}

extension ServiceRollupNote {
    var text: String {
        switch self {
        case .onTarget: String(localized: ServiceStrings.noteOnTarget)
        case .target(let measure): String(localized: ServiceStrings.noteTarget(measure.text))
        case .downFrom(let count): String(localized: ServiceStrings.noteDownFromCount(count))
        }
    }
}

extension UptimeHistory {
    var values: [Double] { downtimeMinutes.map(Double.init) }

    var startLabel: String { firstDay.shortDateText }

    /// The label under the last bar: the worst day, or that there was none.
    var endLabel: String {
        guard let worst = worstDay else { return String(localized: ServiceStrings.uptimeEndNone) }
        return String(localized: ServiceStrings.uptimeEndWorst(worst.day.shortDateText, worst.minutes))
    }

    var summary: String { String(localized: ServiceStrings.uptimeSummary(downtimeMinutes.count, endLabel)) }
}
