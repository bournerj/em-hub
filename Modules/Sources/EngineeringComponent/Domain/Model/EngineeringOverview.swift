import EMCore
import Foundation

/// The seven measures of engineering performance.
public enum MetricKind: String, CaseIterable, Sendable {
    case diffsPerEngineer, leadTime, deploymentFrequency, changeFailureRate
    case recoveryTime, dxiSurvey, newCapabilityWork
}

/// The line under a metric. The UI words each case in the user's language.
public enum MetricNote: Hashable, Sendable {
    case raisedFrom(Measure)
    case loweredFrom(Measure)
    case levelWithLastMonth
    case raisedSince(points: Int, quarter: Int)
    case target(Measure)
}

public struct EngineeringMetric: Identifiable, Hashable, Sendable {
    public let kind: MetricKind
    public let measure: Measure
    public let note: MetricNote
    public let tone: Tone
    public var id: MetricKind { kind }

    public init(kind: MetricKind, measure: Measure, note: MetricNote, tone: Tone) {
        self.kind = kind
        self.measure = measure
        self.note = note
        self.tone = tone
    }
}

public enum BuildStatus: Hashable, Sendable {
    case passing
    case failing(since: Date)
}

public struct RepositorySummary: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let openPullRequests: Int
    public let mainBuild: BuildStatus
    public let flakyTests: Int
    public let flakyTone: Tone

    public init(id: String, name: String, openPullRequests: Int, mainBuild: BuildStatus, flakyTests: Int, flakyTone: Tone) {
        self.id = id
        self.name = name
        self.openPullRequests = openPullRequests
        self.mainBuild = mainBuild
        self.flakyTests = flakyTests
        self.flakyTone = flakyTone
    }
}

/// A pull request waiting for someone to review it.
public struct PullRequest: Identifiable, Hashable, Sendable {
    /// A review that has waited this long needs attention.
    public static let reviewTarget: Duration = .seconds(48 * 3600)

    public let id: String
    public let repository: String
    public let title: String
    /// Shown as written, such as "Leo M.".
    public let author: String
    public let waiting: Duration

    public init(id: String, repository: String, title: String, author: String, waiting: Duration) {
        self.id = id
        self.repository = repository
        self.title = title
        self.author = author
        self.waiting = waiting
    }

    public var isOverTarget: Bool { waiting >= Self.reviewTarget }
}

public struct Engineer: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    /// Without the @.
    public let githubHandle: String
    public let focus: String

    public init(id: String, name: String, githubHandle: String, focus: String) {
        self.id = id
        self.name = name
        self.githubHandle = githubHandle
        self.focus = focus
    }
}

public enum ToolingSubject: Hashable, Sendable {
    case runtime(String, on: String)
    case aiAssistantWeeklyActive
}

public enum ToolingStatus: Hashable, Sendable {
    case upgradeBy(Date)
    case endOfLifeSoon
    case adoption(Int, of: Int)

    public var tone: Tone {
        switch self {
        case .upgradeBy: .warn
        case .endOfLifeSoon: .bad
        case .adoption: .neutral
        }
    }
}

public struct ToolingItem: Identifiable, Hashable, Sendable {
    public let id: String
    public let subject: ToolingSubject
    public let status: ToolingStatus

    public init(id: String, subject: ToolingSubject, status: ToolingStatus) {
        self.id = id
        self.subject = subject
        self.status = status
    }
}

/// Everything the Engineering screen shows for one team.
public struct EngineeringOverview: Hashable, Sendable {
    public let metrics: [EngineeringMetric]
    /// All the team's repositories; `repositories` lists the ones worth a look.
    public let repositoryCount: Int
    public let repositories: [RepositorySummary]
    public let reviewQueue: [PullRequest]
    public let engineers: [Engineer]
    public let tooling: [ToolingItem]

    public init(
        metrics: [EngineeringMetric], repositoryCount: Int, repositories: [RepositorySummary],
        reviewQueue: [PullRequest], engineers: [Engineer], tooling: [ToolingItem]
    ) {
        self.metrics = metrics
        self.repositoryCount = repositoryCount
        self.repositories = repositories
        self.reviewQueue = reviewQueue
        self.engineers = engineers
        self.tooling = tooling
    }
}
