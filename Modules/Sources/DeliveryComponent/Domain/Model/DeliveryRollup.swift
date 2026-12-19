import EMCore
import Foundation

/// A piece of planned work on a team's roadmap.
public struct RoadmapBar: Identifiable, Hashable, Sendable {
    public let id: String
    /// What is being built, as the team names it.
    public let title: String
    public let start: Date
    public let end: Date
    /// How far behind plan it is, if it is.
    public let late: Duration?

    public init(id: String, title: String, start: Date, end: Date, late: Duration?) {
        self.id = id
        self.title = title
        self.start = start
        self.end = end
        self.late = late
    }

    public var tone: Tone { late == nil ? .neutral : .warn }
}

public struct RoadmapLane: Identifiable, Hashable, Sendable {
    public let team: String
    public let bars: [RoadmapBar]
    public var id: String { team }

    public init(team: String, bars: [RoadmapBar]) {
        self.team = team
        self.bars = bars
    }
}

/// One team waiting on another.
public struct CrossTeamDependency: Identifiable, Hashable, Sendable {
    public let id: String
    public let work: String
    public let team: String
    public let waitingOn: String
    public let age: Duration

    public init(id: String, work: String, team: String, waitingOn: String, age: Duration) {
        self.id = id
        self.work = work
        self.team = team
        self.waitingOn = waitingOn
        self.age = age
    }

    /// Four days or more is urgent; two days needs attention.
    public var tone: Tone {
        if age >= .seconds(4 * 86400) { .bad } else if age >= .seconds(2 * 86400) { .warn } else { .neutral }
    }
}

/// One team's lead time, for the Head of Engineering. It is compared only with
/// the team's own earlier weeks, never with another team.
public struct TeamLeadTime: Identifiable, Hashable, Sendable {
    public let team: String
    public let history: LeadTimeHistory
    public var id: String { team }

    public init(team: String, history: LeadTimeHistory) {
        self.team = team
        self.history = history
    }

    /// The average of the team's last four weekly medians, in days.
    public var recent: Double? { history.recent }
    /// The four weeks before those. Nil without eight weeks of history.
    public var earlier: Double? { history.earlier }
    public var change: Double? { history.change }
    public var tone: Tone { history.tone }
}

/// The roadmap and dependencies across teams, for the Head of Engineering.
public struct DeliveryRollup: Hashable, Sendable {
    /// The first day on the roadmap.
    public let start: Date
    /// The last day on the roadmap.
    public let end: Date
    /// Alphabetical, never ranked.
    public let lanes: [RoadmapLane]
    /// Oldest first.
    public let dependencies: [CrossTeamDependency]
    /// Alphabetical, never ranked. Empty when the history isn't kept.
    public let leadTimes: [TeamLeadTime]

    public init(
        start: Date, end: Date, lanes: [RoadmapLane], dependencies: [CrossTeamDependency], leadTimes: [TeamLeadTime] = []
    ) {
        self.leadTimes = leadTimes.sorted { $0.team < $1.team }
        self.start = start
        self.end = end
        self.lanes = lanes
        self.dependencies = dependencies
    }
}

extension DeliveryRollup {
    /// The same rollup with each team's lead time added.
    func withLeadTimes(_ leadTimes: [TeamLeadTime]) -> DeliveryRollup {
        DeliveryRollup(start: start, end: end, lanes: lanes, dependencies: dependencies, leadTimes: leadTimes)
    }
}
