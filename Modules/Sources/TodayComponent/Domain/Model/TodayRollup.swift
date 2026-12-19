import EMCore
import Foundation

/// Who wrote a message in an escalation thread. Each screen knows which side
/// is the viewer, so "you" is decided there, not here.
public enum ThreadAuthor: Hashable, Sendable, Codable {
    case headOfEngineering
    /// A manager, by name.
    case manager(String)
}

public struct ThreadMessage: Identifiable, Hashable, Sendable, Codable {
    public let id: String
    public let author: ThreadAuthor
    public let text: String
    public let date: Date

    public init(id: String, author: ThreadAuthor, text: String, date: Date) {
        self.id = id
        self.author = author
        self.text = text
        self.date = date
    }
}

/// Something that needs the Head of Engineering: an escalation from a manager,
/// a major incident, or a threshold that has been crossed.
public struct HeadItem: Identifiable, Hashable, Sendable {
    public let id: String
    /// Escalated, incident or threshold.
    public let level: AttentionLevel
    public let title: String
    /// The teams it involves; empty means every team.
    public let teams: [String]
    /// What the source says about it, such as a manager's note or an incident's state.
    public let detail: String
    /// Who passed it up, for an escalation.
    public let escalatedBy: String?
    public let waiting: Duration
    /// The conversation about it, oldest first. Only escalations have one.
    public let thread: [ThreadMessage]
    public let isAcknowledged: Bool

    public init(
        id: String, level: AttentionLevel, title: String, teams: [String], detail: String,
        escalatedBy: String?, waiting: Duration, thread: [ThreadMessage] = [], isAcknowledged: Bool = false
    ) {
        self.thread = thread
        self.isAcknowledged = isAcknowledged
        self.id = id
        self.level = level
        self.title = title
        self.teams = teams
        self.detail = detail
        self.escalatedBy = escalatedBy
        self.waiting = waiting
    }
}

public enum DeliveryGlance: Hashable, Sendable {
    case sprintOnTrack
    case kanbanFlowSteady
    /// A piece of work is behind plan. The name is the team's own.
    case late(String, by: Duration)

    public var tone: Tone {
        switch self {
        case .late: .warn
        default: .neutral
        }
    }
}

public enum SpendGlance: Hashable, Sendable {
    case onBudget
    /// The forecast is over budget: 0.12 is 12% over.
    case over(Double)

    public var tone: Tone {
        switch self {
        case .onBudget: .neutral
        case .over: .warn
        }
    }
}

/// One line per team: how each area is doing, with no ranking between teams.
public struct TeamGlance: Identifiable, Hashable, Sendable {
    public let team: String
    public let delivery: DeliveryGlance
    /// 0.97 is 97% of tickets within their SLA.
    public let serviceSla: Double
    public let securityOverdue: Int
    public let spend: SpendGlance
    public let size: Int
    public let openRoles: Int
    public var id: String { team }

    public init(
        team: String, delivery: DeliveryGlance, serviceSla: Double, securityOverdue: Int, spend: SpendGlance,
        size: Int, openRoles: Int
    ) {
        self.team = team
        self.delivery = delivery
        self.serviceSla = serviceSla
        self.securityOverdue = securityOverdue
        self.spend = spend
        self.size = size
        self.openRoles = openRoles
    }

    /// Under 95% within SLA needs attention.
    public var slaTone: Tone { serviceSla < 0.95 ? .warn : .neutral }
    public var securityTone: Tone { securityOverdue > 0 ? .bad : .neutral }
}

extension HeadItem {
    /// Only an escalation can be acknowledged or replied to.
    public var canRespond: Bool { level == .escalated }

    func acknowledged() -> HeadItem {
        HeadItem(
            id: id, level: level, title: title, teams: teams, detail: detail, escalatedBy: escalatedBy,
            waiting: waiting, thread: thread, isAcknowledged: true
        )
    }

    func replying(_ message: ThreadMessage) -> HeadItem {
        HeadItem(
            id: id, level: level, title: title, teams: teams, detail: detail, escalatedBy: escalatedBy,
            waiting: waiting, thread: thread + [message], isAcknowledged: true
        )
    }
}

/// What the Head of Engineering sees on Today.
public struct TodayRollup: Hashable, Sendable {
    public let date: Date
    /// Most urgent first.
    public let items: [HeadItem]
    /// Alphabetical, never ranked.
    public let teams: [TeamGlance]

    public init(date: Date, items: [HeadItem], teams: [TeamGlance]) {
        self.date = date
        self.items = items
        self.teams = teams
    }
}

extension TodayRollup {
    /// The same Today with one item swapped for its new version.
    public func replacing(_ item: HeadItem) -> TodayRollup {
        TodayRollup(date: date, items: items.map { $0.id == item.id ? item : $0 }, teams: teams)
    }
}

/// Why acknowledging or replying did not work.
public enum HeadItemActionError: Error, Equatable, Sendable {
    case unavailable
    case notFound
    /// The reply had nothing in it.
    case emptyReply
    /// Incidents and thresholds have no thread to answer.
    case notAnEscalation
}

public enum TodayRollupError: Error, Equatable, Sendable {
    case unavailable
}
