import EMCore
import Foundation

/// One team's value for a measure, with how it moved against the team's own
/// previous period. A team is only ever compared with its own past.
public struct TeamMetric: Hashable, Sendable {
    public let measure: Measure
    /// The change on the previous 90 days, in the measure's own unit. For a
    /// percentage this is percentage points.
    public let change: Double
    public let tone: Tone

    public init(measure: Measure, change: Double, tone: Tone) {
        self.measure = measure
        self.change = change
        self.tone = tone
    }
}

public struct TeamPerformance: Identifiable, Hashable, Sendable {
    public let team: String
    public let leadTime: TeamMetric
    public let deployments: TeamMetric
    public let changeFailures: TeamMetric
    public let recovery: TeamMetric
    public let developerExperience: TeamMetric
    public var id: String { team }

    public init(
        team: String, leadTime: TeamMetric, deployments: TeamMetric, changeFailures: TeamMetric,
        recovery: TeamMetric, developerExperience: TeamMetric
    ) {
        self.team = team
        self.leadTime = leadTime
        self.deployments = deployments
        self.changeFailures = changeFailures
        self.recovery = recovery
        self.developerExperience = developerExperience
    }

    /// In the order of the table's columns.
    public var metrics: [TeamMetric] { [leadTime, deployments, changeFailures, recovery, developerExperience] }
}

public enum TechDebtDeadline: Hashable, Sendable {
    case beforeMigrationEnds
    case by(Date)

    public var tone: Tone {
        switch self {
        case .beforeMigrationEnds: .bad
        case .by: .warn
        }
    }
}

/// Something old that must be replaced or upgraded.
public struct TechDebtItem: Identifiable, Hashable, Sendable {
    public let id: String
    /// What it is, as the team names it.
    public let title: String
    public let team: String
    public let deadline: TechDebtDeadline

    public init(id: String, title: String, team: String, deadline: TechDebtDeadline) {
        self.id = id
        self.title = title
        self.team = team
        self.deadline = deadline
    }
}

/// Engineering across teams, for the Head of Engineering.
public struct EngineeringRollup: Hashable, Sendable {
    public let metrics: [EngineeringMetric]
    /// Alphabetical, never ranked.
    public let teams: [TeamPerformance]
    /// Most urgent first.
    public let techDebt: [TechDebtItem]

    public init(metrics: [EngineeringMetric], teams: [TeamPerformance], techDebt: [TechDebtItem]) {
        self.metrics = metrics
        self.teams = teams
        self.techDebt = techDebt
    }
}
