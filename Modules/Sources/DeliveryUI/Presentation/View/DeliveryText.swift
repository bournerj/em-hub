import DeliveryComponent
import DesignSystem
import EMCore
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

extension Duration {
    /// "3 days", "5 hours".
    var waitText: String {
        formatted(.units(allowed: [.days, .hours, .minutes], width: .wide, maximumUnitCount: 1))
    }
}

extension Date {
    /// "6 Jan".
    var shortDateText: String { formatted(.dateTime.day().month(.abbreviated)) }
}

extension DeliveryMeasure {
    var text: String {
        switch self {
        case .percent(let value): value.formatted(.percent.precision(.fractionLength(0)))
        case .count(let value): value.formatted()
        case .date(let date): date.shortDateText
        case .days(let value): String(localized: DeliveryStrings.valueDays(value.formatted(.number.precision(.fractionLength(1)))))
        }
    }
}

extension DeliveryMetricKind {
    var title: LocalizedStringResource {
        switch self {
        case .sprintProgress: DeliveryStrings.metricSprintProgress
        case .blocked: DeliveryStrings.metricBlocked
        case .unplannedWork: DeliveryStrings.metricUnplannedWork
        case .carriedOver: DeliveryStrings.metricCarriedOver
        case .nextRelease: DeliveryStrings.metricNextRelease
        case .leadTime: DeliveryStrings.metricLeadTime
        }
    }
}

extension ReleaseStatus {
    var text: String {
        switch self {
        case .onTrack: String(localized: DeliveryStrings.releaseOnTrack)
        case .atRisk: String(localized: DeliveryStrings.releaseAtRisk)
        }
    }
}

extension DeliveryNote {
    var text: String {
        switch self {
        case .pointsDone(let done, let total): String(localized: DeliveryStrings.notePointsDone(done, total))
        case .nothingBlocked: String(localized: DeliveryStrings.noteNothingBlocked)
        case .blockedItem(let key, let age): String(localized: DeliveryStrings.noteBlockedItem(key, age.waitText))
        case .upFrom(let value): String(localized: DeliveryStrings.noteUpFrom(DeliveryMeasure.percent(value).text))
        case .downFrom(let value): String(localized: DeliveryStrings.noteDownFrom(DeliveryMeasure.percent(value).text))
        case .fromSprint(let number): String(localized: DeliveryStrings.noteFromSprint(number))
        case .release(let name, let status): String(localized: DeliveryStrings.noteRelease(name, status.text))
        case .leadTimeUp(let value): String(localized: DeliveryStrings.noteUpFrom(DeliveryMeasure.days(value).text))
        case .leadTimeDown(let value): String(localized: DeliveryStrings.noteDownFrom(DeliveryMeasure.days(value).text))
        case .leadTimeSteady: String(localized: DeliveryStrings.noteLeadTimeSteady)
        case .leadTimeWeeks(let weeks): String(localized: DeliveryStrings.noteLeadTimeWeeks(weeks))
        }
    }
}

extension Sprint {
    var subtitle: String { String(localized: DeliveryStrings.subtitleSprint(number, day, length)) }
}

extension WorkStatus {
    var title: LocalizedStringResource {
        switch self {
        case .todo: DeliveryStrings.columnTodo
        case .inProgress: DeliveryStrings.columnInProgress
        case .inReview: DeliveryStrings.columnInReview
        case .done: DeliveryStrings.columnDone
        }
    }
}

extension WorkItem {
    var line: String { String(localized: DeliveryStrings.cardLine(key, title)) }

    /// The text on the board card.
    var cardText: String { isBlocked ? String(localized: DeliveryStrings.cardBlocked(line)) : line }

    var eyebrow: String {
        if let blocker { String(localized: DeliveryStrings.panelBlocked(blocker.age.waitText)) }
        else { String(localized: status.title) }
    }

    var pointsText: String {
        points.map { $0.formatted() } ?? String(localized: DeliveryStrings.pointsNotEstimated)
    }

    var facts: [DSFact] {
        var facts = [
            DSFact(label: DeliveryStrings.factStatus, value: String(localized: status.title)),
            DSFact(label: DeliveryStrings.factOwner, value: owner),
            DSFact(label: DeliveryStrings.factPoints, value: pointsText),
        ]
        if let blocker { facts.append(DSFact(label: DeliveryStrings.factWaitingOn, value: blocker.waitingOn)) }
        if let milestone { facts.append(DSFact(label: DeliveryStrings.factMilestone, value: milestone)) }
        return facts
    }
}

extension WorkEvent {
    var line: String { String(localized: DeliveryStrings.eventLine(date.shortDateText, text)) }
}

extension Dependency {
    var work: String { key.map { String(localized: DeliveryStrings.cardLine($0, title)) } ?? title }
}

// MARK: Head of Engineering

extension Duration {
    /// "2 weeks", "3 days".
    var latenessText: String {
        formatted(.units(allowed: [.weeks, .days], width: .wide, maximumUnitCount: 1))
    }
}

extension RoadmapBar {
    /// "Passkey sign-in, 2 weeks late", or just the title.
    var text: String {
        guard let late else { return title }
        return String(localized: DeliveryStrings.roadmapLate(title, late.latenessText))
    }

    var spokenText: String {
        String(localized: DeliveryStrings.roadmapSpoken(text, start.longDateText, end.longDateText))
    }
}

extension DeliveryRollup {
    /// "December to April".
    var rangeText: String {
        let last = Calendar.current.date(byAdding: .day, value: -1, to: end) ?? end
        return String(localized: DeliveryStrings.metaRoadmapRange(start.monthText, last.monthText))
    }

    /// Where a date falls along the roadmap, from 0 to 1.
    func fraction(of date: Date) -> Double {
        let span = end.timeIntervalSince(start)
        guard span > 0 else { return 0 }
        return date.timeIntervalSince(start) / span
    }

    /// The first of each month on the roadmap, at its place on the axis.
    var axisMonths: [DSRoadmapMonth] {
        let calendar = Calendar.current
        var months: [DSRoadmapMonth] = []
        var date = start
        var index = 0
        while date < end {
            months.append(DSRoadmapMonth(id: index, label: date.monthAbbreviatedText, position: fraction(of: date)))
            guard let next = calendar.date(byAdding: .month, value: 1, to: date) else { break }
            date = next
            index += 1
        }
        return months
    }
}

extension Date {
    /// "Dec".
    var monthAbbreviatedText: String { formatted(.dateTime.month(.abbreviated)) }
    /// "December".
    var monthText: String { formatted(.dateTime.month(.wide)) }
    /// "15 December".
    var longDateText: String { formatted(.dateTime.day().month(.wide)) }
}

extension LeadTimeHistory {
    var values: [Double] { medianDays }

    var startLabel: String { firstWeek.shortDateText }

    /// The label under the last bar: last week's figure.
    var endLabel: String {
        guard let last = medianDays.last else { return "" }
        return String(localized: DeliveryStrings.leadTimeChartEnd(DeliveryMeasure.days(last).text))
    }

    var summary: String { String(localized: DeliveryStrings.leadTimeChartSummary(medianDays.count, endLabel)) }
}

extension TeamLeadTime {
    var recentText: String { recent.map { DeliveryMeasure.days($0).text } ?? String(localized: DeliveryStrings.noLeadTime) }
    var earlierText: String { earlier.map { DeliveryMeasure.days($0).text } ?? String(localized: DeliveryStrings.noLeadTime) }

    /// How the team's last four weeks compare with its own four before, in words.
    var trendText: String {
        guard let change else { return String(localized: DeliveryStrings.trendNoComparison) }
        let rounded = Int((abs(change) * 100).rounded())
        if rounded < 10 { return String(localized: DeliveryStrings.trendSteady) }
        let percent = (Double(rounded) / 100).formatted(.percent.precision(.fractionLength(0)))
        return change > 0
            ? String(localized: DeliveryStrings.trendLonger(percent))
            : String(localized: DeliveryStrings.trendShorter(percent))
    }
}
