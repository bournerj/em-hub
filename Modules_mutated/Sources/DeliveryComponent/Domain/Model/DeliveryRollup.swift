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

    public init(start: Date, end: Date, lanes: [RoadmapLane], dependencies: [CrossTeamDependency]) {
        self.start = start
        self.end = end
        self.lanes = lanes
        self.dependencies = dependencies
    }
}
