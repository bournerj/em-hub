import EMCore
import Foundation

public enum ObjectiveStatus: Hashable, Sendable {
    case onTrack, atRisk, offTrack

    public var tone: Tone {
        switch self {
        case .onTrack: .good
        case .atRisk: .warn
        case .offTrack: .bad
        }
    }
}

public enum MeasureUnit: Hashable, Sendable {
    case milliseconds, percent, perWeek
}

/// A key result's current value, kept as a value so the UI formats it for the
/// user's language and region.
public enum KeyResultValue: Hashable, Sendable {
    case measure(Double, MeasureUnit)
    case currency(Decimal, code: String)
    case date(Date)
    case fraction(done: Int, of: Int)
    case done
    case notYet
}

public struct KeyResult: Identifiable, Hashable, Sendable {
    public let id: String
    /// What is being measured, with its target, as written in the objective.
    public let title: String
    public let value: KeyResultValue

    public init(id: String, title: String, value: KeyResultValue) {
        self.id = id
        self.title = title
        self.value = value
    }
}

/// A team's objective for the quarter.
public struct TeamObjective: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let team: String
    /// From 0 to 100.
    public let progress: Int
    public let status: ObjectiveStatus
    public let keyResults: [KeyResult]

    public init(id: String, title: String, team: String, progress: Int, status: ObjectiveStatus, keyResults: [KeyResult]) {
        self.id = id
        self.title = title
        self.team = team
        self.progress = progress
        self.status = status
        self.keyResults = keyResults
    }
}

/// A company objective, with the team objectives that feed it that the viewer
/// may see.
public struct CompanyObjective: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let teamObjectives: [TeamObjective]

    public init(id: String, title: String, teamObjectives: [TeamObjective]) {
        self.id = id
        self.title = title
        self.teamObjectives = teamObjectives
    }

    /// The average progress of the team objectives, rounded.
    public var overallProgress: Int {
        guard !teamObjectives.isEmpty else { return 0 }
        let total = teamObjectives.reduce(0) { $0 + $1.progress }
        return Int((Double(total) / Double(teamObjectives.count)).rounded())
    }
}

public struct GoalPeriod: Hashable, Sendable {
    public let year: Int
    /// 1 to 4.
    public let quarter: Int

    public init(year: Int, quarter: Int) {
        self.year = year
        self.quarter = quarter
    }
}

/// Who is looking. It decides which team objectives come back.
public enum GoalsAudience: Hashable, Sendable {
    /// Sees only their own team's objectives.
    case engineeringManager(team: String)
    /// Sees every team's objectives, grouped under company objectives.
    case headOfEngineering
}

public struct GoalsOverview: Hashable, Sendable {
    public let audience: GoalsAudience
    public let period: GoalPeriod
    /// Only company objectives with at least one visible team objective.
    public let companyObjectives: [CompanyObjective]

    public init(audience: GoalsAudience, period: GoalPeriod, companyObjectives: [CompanyObjective]) {
        self.audience = audience
        self.period = period
        self.companyObjectives = companyObjectives
    }
}

public enum GoalsError: Error, Equatable, Sendable {
    case unavailable
}
