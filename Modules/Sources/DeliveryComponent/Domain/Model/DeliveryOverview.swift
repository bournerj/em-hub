import EMCore
import Foundation

/// A number, percentage or date, kept as a value so the UI formats it for the
/// user's language and region.
public enum DeliveryMeasure: Hashable, Sendable {
    /// 0.68 is 68%.
    case percent(Double)
    case count(Int)
    case date(Date)
}

public enum DeliveryMetricKind: String, CaseIterable, Sendable {
    case sprintProgress, blocked, unplannedWork, carriedOver, nextRelease
}

public enum ReleaseStatus: Hashable, Sendable {
    case onTrack, atRisk
}

/// The line under a figure. The UI words each case in the user's language.
public enum DeliveryNote: Hashable, Sendable {
    case pointsDone(done: Int, total: Int)
    case nothingBlocked
    /// The first blocked item and how long it has been blocked.
    case blockedItem(key: String, age: Duration)
    case upFrom(Double)
    case downFrom(Double)
    case fromSprint(Int)
    case release(name: String, status: ReleaseStatus)
}

public struct DeliveryMetric: Identifiable, Hashable, Sendable {
    public let kind: DeliveryMetricKind
    public let measure: DeliveryMeasure
    public let note: DeliveryNote
    public let tone: Tone
    public var id: DeliveryMetricKind { kind }

    public init(kind: DeliveryMetricKind, measure: DeliveryMeasure, note: DeliveryNote, tone: Tone) {
        self.kind = kind
        self.measure = measure
        self.note = note
        self.tone = tone
    }
}

public struct Sprint: Hashable, Sendable {
    public let number: Int
    public let day: Int
    public let length: Int

    public init(number: Int, day: Int, length: Int) {
        self.number = number
        self.day = day
        self.length = length
    }
}

public enum WorkStatus: CaseIterable, Hashable, Sendable {
    case todo, inProgress, inReview, done
}

public struct WorkEvent: Identifiable, Hashable, Sendable {
    public let id: String
    public let date: Date
    public let text: String

    public init(id: String, date: Date, text: String) {
        self.id = id
        self.date = date
        self.text = text
    }
}

/// Why a work item cannot move.
public struct Blocker: Hashable, Sendable {
    public let waitingOn: String
    public let age: Duration

    public init(waitingOn: String, age: Duration) {
        self.waitingOn = waitingOn
        self.age = age
    }
}

public struct WorkItem: Identifiable, Hashable, Sendable {
    public let id: String
    /// The tracker's key, such as "PAY-482".
    public let key: String
    public let title: String
    public let summary: String
    public let status: WorkStatus
    public let owner: String
    /// Nil until the team has estimated it.
    public let points: Int?
    public let milestone: String?
    public let blocker: Blocker?
    public let history: [WorkEvent]

    public init(
        id: String, key: String, title: String, summary: String = "", status: WorkStatus, owner: String,
        points: Int?, milestone: String? = nil, blocker: Blocker? = nil, history: [WorkEvent] = []
    ) {
        self.id = id
        self.key = key
        self.title = title
        self.summary = summary
        self.status = status
        self.owner = owner
        self.points = points
        self.milestone = milestone
        self.blocker = blocker
        self.history = history
    }

    public var isBlocked: Bool { blocker != nil }
}

public struct Milestone: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let target: Date
    public let forecast: Date
    /// Time from now until the target.
    public let targetIn: Duration

    public init(id: String, name: String, target: Date, forecast: Date, targetIn: Duration) {
        self.id = id
        self.name = name
        self.target = target
        self.forecast = forecast
        self.targetIn = targetIn
    }

    public var slip: Duration { Duration.seconds(Int(forecast.timeIntervalSince(target))) }

    /// A forecast later than the target needs attention, and urgent once it is
    /// a month late. On time and due within a month is good.
    public var forecastTone: Tone {
        if slip > .seconds(28 * 86400) { .bad }
        else if slip > .zero { .warn }
        else if targetIn < .seconds(30 * 86400) { .good }
        else { .neutral }
    }
}

/// Work waiting on another team.
public struct Dependency: Identifiable, Hashable, Sendable {
    public let id: String
    public let key: String?
    public let title: String
    public let waitingOn: String
    public let age: Duration

    public init(id: String, key: String?, title: String, waitingOn: String, age: Duration) {
        self.id = id
        self.key = key
        self.title = title
        self.waitingOn = waitingOn
        self.age = age
    }

    /// Three days or more is urgent.
    public var tone: Tone { age >= .seconds(3 * 86400) ? .bad : .warn }
}

public struct DeliveryOverview: Hashable, Sendable {
    public let sprint: Sprint
    public let metrics: [DeliveryMetric]
    public let items: [WorkItem]
    public let milestones: [Milestone]
    public let dependencies: [Dependency]

    public init(sprint: Sprint, metrics: [DeliveryMetric], items: [WorkItem], milestones: [Milestone], dependencies: [Dependency]) {
        self.sprint = sprint
        self.metrics = metrics
        self.items = items
        self.milestones = milestones
        self.dependencies = dependencies
    }

    public func items(in status: WorkStatus) -> [WorkItem] { items.filter { $0.status == status } }
}

public enum DeliveryError: Error, Equatable, Sendable {
    case unavailable
}
