import EMCore
import Foundation

/// A number with its unit, kept as a value so the UI formats it for the user's
/// language and region.
public enum ServiceMeasure: Hashable, Sendable {
    /// 0.94 is 94%.
    case percent(Double, decimals: Int)
    case milliseconds(Int)
    case minutes(Int)
    case rating(Double)
    case count(Int)
}

public enum ServiceMetricKind: String, CaseIterable, Sendable {
    case ticketsWithinSla, crashFreeSessions, apiResponseP95, webUptime, errorBudgetLeft, appStoreRating
}

/// The line under a metric. The UI words each case in the user's language.
public enum ServiceNote: Hashable, Sendable {
    case target(ServiceMeasure)
    case loweredFrom(ServiceMeasure)
    case mobileLevel
    case newReviews(Int)
}

public struct ServiceMetric: Identifiable, Hashable, Sendable {
    public let kind: ServiceMetricKind
    public let measure: ServiceMeasure
    public let note: ServiceNote
    public let tone: Tone
    public var id: ServiceMetricKind { kind }

    public init(kind: ServiceMetricKind, measure: ServiceMeasure, note: ServiceNote, tone: Tone) {
        self.kind = kind
        self.measure = measure
        self.note = note
        self.tone = tone
    }
}

public enum TicketOwner: Hashable, Sendable {
    case person(String)
    case unassigned
}

public struct ActivityEntry: Identifiable, Hashable, Sendable {
    public let id: String
    public let time: Date
    public let text: String

    public init(id: String, time: Date, text: String) {
        self.id = id
        self.time = time
        self.text = text
    }
}

/// A support ticket with a deadline to resolve it.
public struct SupportTicket: Identifiable, Hashable, Sendable {
    public let id: String
    /// The key in the support system, such as "SUP-2291".
    public let key: String
    public let title: String
    public let summary: String
    /// 1 is the most urgent.
    public let priority: Int
    public let owner: TicketOwner
    public let service: String
    public let raised: Date
    public let resolveBy: Date
    /// Time left before the SLA is breached.
    public let slaLeft: Duration
    public let activity: [ActivityEntry]

    public init(
        id: String, key: String, title: String, summary: String, priority: Int, owner: TicketOwner,
        service: String, raised: Date, resolveBy: Date, slaLeft: Duration, activity: [ActivityEntry]
    ) {
        self.id = id
        self.key = key
        self.title = title
        self.summary = summary
        self.priority = priority
        self.owner = owner
        self.service = service
        self.raised = raised
        self.resolveBy = resolveBy
        self.slaLeft = slaLeft
        self.activity = activity
    }

    /// Under four hours is urgent; under a day needs attention.
    public var slaTone: Tone {
        if slaLeft < .seconds(4 * 3600) { .bad }
        else if slaLeft < .seconds(24 * 3600) { .warn }
        else { .neutral }
    }
}

public struct IncidentSummary: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let date: Date
    public let severity: Int
    public let actionsOpen: Int

    public init(id: String, title: String, date: Date, severity: Int, actionsOpen: Int) {
        self.id = id
        self.title = title
        self.date = date
        self.severity = severity
        self.actionsOpen = actionsOpen
    }
}

public enum ShiftStart: Hashable, Sendable {
    case thisWeek
    case from(Date)
}

public struct OnCallShift: Identifiable, Hashable, Sendable {
    public let id: String
    public let start: ShiftStart
    public let primary: String
    public let secondary: String

    public init(id: String, start: ShiftStart, primary: String, secondary: String) {
        self.id = id
        self.start = start
        self.primary = primary
        self.secondary = secondary
    }
}

/// How long the website was down on each of the last days, from which its
/// uptime is worked out. The headline figure and the chart read the same days,
/// so they can't disagree.
public struct UptimeHistory: Hashable, Sendable {
    public static let minutesPerDay = 24 * 60
    /// The uptime the website has to meet.
    public static let webTarget = 0.999
    /// With less than this share of the error budget left, it needs attention.
    public static let lowErrorBudget = 0.3

    /// The share of the error budget still unspent. The budget is the downtime
    /// the target allows over these days: 43.2 minutes in 30 days at 99.9%.
    /// It is 1 with no downtime, and stays at 0 once it has all been spent.
    public var errorBudgetLeft: Double {
        let allowed = (1 - Self.webTarget) * Double(downtimeMinutes.count * Self.minutesPerDay)
        guard allowed > 0 else { return 1 }
        return max(0, 1 - Double(downtimeMinutes.reduce(0, +)) / allowed)
    }

    /// The first day in the history.
    public let firstDay: Date
    /// Whole minutes down on each day, oldest first, ending yesterday.
    public let downtimeMinutes: [Int]

    public init(firstDay: Date, downtimeMinutes: [Int]) {
        self.firstDay = firstDay
        self.downtimeMinutes = downtimeMinutes
    }

    public var lastDay: Date {
        Calendar.current.date(byAdding: .day, value: max(downtimeMinutes.count - 1, 0), to: firstDay) ?? firstDay
    }

    public var totalDowntimeMinutes: Int { downtimeMinutes.reduce(0, +) }

    /// The share of the whole period the site was up. 0.9996 is 99.96%. 1 with no history.
    public var uptime: Double {
        guard !downtimeMinutes.isEmpty else { return 1 }
        return 1 - Double(totalDowntimeMinutes) / Double(downtimeMinutes.count * Self.minutesPerDay)
    }

    /// How many days had any downtime.
    public var daysWithDowntime: Int { downtimeMinutes.filter { $0 > 0 }.count }

    /// The day with the most downtime, if any day had some. The earliest wins a tie.
    public var worstDay: (day: Date, minutes: Int)? {
        guard let minutes = downtimeMinutes.max(), minutes > 0, let index = downtimeMinutes.firstIndex(of: minutes),
              let day = Calendar.current.date(byAdding: .day, value: index, to: firstDay) else { return nil }
        return (day, minutes)
    }

    /// Whether the uptime meets a target such as 0.999.
    public func meets(target: Double) -> Bool { uptime >= target }
}

/// Everything the Service screen shows for one team.
public struct ServiceOverview: Hashable, Sendable {
    public let metrics: [ServiceMetric]
    /// Soonest to breach first.
    public let tickets: [SupportTicket]
    public let incidents: [IncidentSummary]
    public let onCall: [OnCallShift]
    public let pagesOutOfHoursThisWeek: Int
    /// The last days of website downtime, when that history is kept.
    public let uptimeHistory: UptimeHistory?

    public init(
        metrics: [ServiceMetric], tickets: [SupportTicket], incidents: [IncidentSummary],
        onCall: [OnCallShift], pagesOutOfHoursThisWeek: Int, uptimeHistory: UptimeHistory? = nil
    ) {
        self.uptimeHistory = uptimeHistory
        self.metrics = metrics
        self.tickets = tickets
        self.incidents = incidents
        self.onCall = onCall
        self.pagesOutOfHoursThisWeek = pagesOutOfHoursThisWeek
    }
}

public enum ServiceError: Error, Equatable, Sendable {
    case notFound
    case unavailable
}
