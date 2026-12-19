import EMCore
import Foundation

/// A number, percentage or date, kept as a value so the UI formats it for the
/// user's language and region.
public enum DeliveryMeasure: Hashable, Sendable {
    /// 0.68 is 68%.
    case percent(Double)
    case count(Int)
    case date(Date)
    /// A length of time in days, such as 3.4.
    case days(Double)
}

public enum DeliveryMetricKind: String, CaseIterable, Sendable {
    case sprintProgress, blocked, unplannedWork, carriedOver, nextRelease, leadTime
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
    /// Lead time over the last few weeks is longer than the few weeks before, which were this many days.
    case leadTimeUp(from: Double)
    case leadTimeDown(from: Double)
    case leadTimeSteady
    /// With too little history to compare, how many weeks the figure covers.
    case leadTimeWeeks(Int)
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

/// How long work took from its first commit to running in production: the
/// median number of days for the work that reached production in each week.
/// The headline figure and the chart read the same weeks, so they can't disagree.
public struct LeadTimeHistory: Hashable, Sendable {
    /// How many weeks the headline figure covers, and the same number before it for comparison.
    public static let headlineWeeks = 4

    /// The Monday of the first week.
    public let firstWeek: Date
    /// The median in days for each week, oldest first, ending with last week.
    public let medianDays: [Double]

    public init(firstWeek: Date, medianDays: [Double]) {
        self.firstWeek = firstWeek
        self.medianDays = medianDays
    }

    public var lastWeek: Date? {
        guard !medianDays.isEmpty else { return nil }
        return Calendar.current.date(byAdding: .weekOfYear, value: medianDays.count - 1, to: firstWeek)
    }

    /// The average of the last four weekly medians. Nil with no history.
    public var recent: Double? { average(of: medianDays.suffix(Self.headlineWeeks)) }

    /// The average of the four weeks before those. Nil without eight weeks of history.
    public var earlier: Double? {
        guard medianDays.count >= 2 * Self.headlineWeeks else { return nil }
        return average(of: medianDays.dropLast(Self.headlineWeeks).suffix(Self.headlineWeeks))
    }

    /// How far the recent figure is above the earlier one. 0.2 is 20% longer.
    public var change: Double? {
        guard let recent, let earlier, earlier > 0 else { return nil }
        return recent / earlier - 1
    }

    /// 20% longer needs attention; 10% shorter is good news.
    public var tone: Tone {
        guard let change else { return .neutral }
        // Rounded so that exactly 20% isn't lost to the way fractions are stored.
        let rounded = (change * 10_000).rounded() / 10_000
        if rounded >= 0.2 { return .warn }
        if rounded <= -0.1 { return .good }
        return .neutral
    }

    private func average(of values: ArraySlice<Double>) -> Double? {
        values.isEmpty ? nil : values.reduce(0, +) / Double(values.count)
    }
}

public struct DeliveryOverview: Hashable, Sendable {
    public let sprint: Sprint
    public let metrics: [DeliveryMetric]
    public let items: [WorkItem]
    public let milestones: [Milestone]
    public let dependencies: [Dependency]
    /// Lead time week by week, when that history is kept.
    public let leadTime: LeadTimeHistory?

    public init(
        sprint: Sprint, metrics: [DeliveryMetric], items: [WorkItem], milestones: [Milestone], dependencies: [Dependency],
        leadTime: LeadTimeHistory? = nil
    ) {
        self.leadTime = leadTime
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
