import EMCore
import Foundation

public struct BuildRun: Identifiable, Hashable, Sendable {
    public let id: String
    /// The commit's message, as written.
    public let commit: String
    public let passed: Bool
    public let finishedAt: Date

    public init(id: String, commit: String, passed: Bool, finishedAt: Date) {
        self.id = id
        self.commit = commit
        self.passed = passed
        self.finishedAt = finishedAt
    }
}

public struct FlakyTest: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let failed: Int
    public let runs: Int

    public init(id: String, name: String, failed: Int, runs: Int) {
        self.id = id
        self.name = name
        self.failed = failed
        self.runs = runs
    }
}

public enum HealthFinding: Hashable, Sendable {
    case runtimeUpgrade(String, by: Date)
    case vulnerability(String, fixIn: Duration)
    case knownBy([String])

    public var tone: Tone {
        switch self {
        case .runtimeUpgrade, .vulnerability: .warn
        case .knownBy: .neutral
        }
    }
}

/// One repository: its build, pull requests, flaky tests and health.
public struct RepositoryDetail: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let ownerTeam: String
    public let mainBuild: BuildStatus
    public let openPullRequests: Int
    public let flakyTestCount: Int
    public let flakyTestsBefore: Int
    public let deploysPerDay: Double
    public let lastDeploy: Date
    public let highVulnerabilities: Int
    public let vulnerabilityFixIn: Duration?
    /// The oldest first; may be fewer than `openPullRequests`.
    public let pullRequests: [PullRequest]
    public let recentBuilds: [BuildRun]
    public let flakyTests: [FlakyTest]
    public let health: [HealthFinding]

    public init(
        id: String, name: String, ownerTeam: String, mainBuild: BuildStatus, openPullRequests: Int,
        flakyTestCount: Int, flakyTestsBefore: Int, deploysPerDay: Double, lastDeploy: Date,
        highVulnerabilities: Int, vulnerabilityFixIn: Duration?, pullRequests: [PullRequest],
        recentBuilds: [BuildRun], flakyTests: [FlakyTest], health: [HealthFinding]
    ) {
        self.id = id
        self.name = name
        self.ownerTeam = ownerTeam
        self.mainBuild = mainBuild
        self.openPullRequests = openPullRequests
        self.flakyTestCount = flakyTestCount
        self.flakyTestsBefore = flakyTestsBefore
        self.deploysPerDay = deploysPerDay
        self.lastDeploy = lastDeploy
        self.highVulnerabilities = highVulnerabilities
        self.vulnerabilityFixIn = vulnerabilityFixIn
        self.pullRequests = pullRequests
        self.recentBuilds = recentBuilds
        self.flakyTests = flakyTests
        self.health = health
    }

    /// How many of the open pull requests have waited past the review target.
    public var pullRequestsOverTarget: Int { pullRequests.filter(\.isOverTarget).count }
}

public enum EngineeringError: Error, Equatable, Sendable {
    case notFound
    case unavailable
}
