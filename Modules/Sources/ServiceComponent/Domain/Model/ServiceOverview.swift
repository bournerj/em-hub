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
    /// The service the figure is about, as named in the source.
    case service(String)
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

/// Everything the Service screen shows for one team.
public struct ServiceOverview: Hashable, Sendable {
    public let metrics: [ServiceMetric]
    /// Soonest to breach first.
    public let tickets: [SupportTicket]
    public let incidents: [IncidentSummary]
    public let onCall: [OnCallShift]
    public let pagesOutOfHoursThisWeek: Int

    public init(
        metrics: [ServiceMetric], tickets: [SupportTicket], incidents: [IncidentSummary],
        onCall: [OnCallShift], pagesOutOfHoursThisWeek: Int
    ) {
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
