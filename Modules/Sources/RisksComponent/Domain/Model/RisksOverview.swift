import EMCore
import Foundation

public enum RiskLevel: Int, Comparable, Hashable, Sendable {
    case low, medium, high

    public static func < (lhs: RiskLevel, rhs: RiskLevel) -> Bool { lhs.rawValue < rhs.rawValue }

    public var tone: Tone {
        switch self {
        case .high: .bad
        case .medium: .warn
        case .low: .neutral
        }
    }
}

/// Who besides the owning team can see a risk.
public enum RiskSharing: Hashable, Sendable {
    /// Only the team's engineering manager.
    case teamOnly
    /// Visible to the Head of Engineering.
    case shared
    /// Handed to the Head of Engineering to act on.
    case escalated

    public var reachesHeadOfEngineering: Bool { self != .teamOnly }
}

public struct Risk: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let summary: String
    public let level: RiskLevel
    public let owner: String
    /// The teams the risk affects.
    public let teams: [String]
    public let sharing: RiskSharing
    public let raised: Date
    public let review: Date
    /// Time until the next review. Negative once the review date has passed.
    public let reviewIn: Duration
    /// The service the risk concerns, if it is about one.
    public let service: String?
    /// What is being done about it, in the words of whoever wrote it.
    public let mitigation: [String]
    /// When the Head of Engineering acknowledged a shared risk.
    public let acknowledged: Date?

    public init(
        id: String, title: String, summary: String, level: RiskLevel, owner: String, teams: [String], sharing: RiskSharing,
        raised: Date, review: Date, reviewIn: Duration, service: String?, mitigation: [String], acknowledged: Date?
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.level = level
        self.owner = owner
        self.teams = teams
        self.sharing = sharing
        self.raised = raised
        self.review = review
        self.reviewIn = reviewIn
        self.service = service
        self.mitigation = mitigation
        self.acknowledged = acknowledged
    }

    /// A review that has been missed needs attention.
    public var reviewTone: Tone { reviewIn < .zero ? .warn : .neutral }
}

public struct Decision: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    /// Why it was decided.
    public let reason: String
    public let decided: Date
    /// The teams it applies to; empty means every team.
    public let teams: [String]
    /// Whether the Head of Engineering can see it.
    public let isShared: Bool

    public init(id: String, title: String, reason: String, decided: Date, teams: [String], isShared: Bool) {
        self.id = id
        self.title = title
        self.reason = reason
        self.decided = decided
        self.teams = teams
        self.isShared = isShared
    }

    public var appliesToEveryTeam: Bool { teams.isEmpty }
}

/// Who is looking. It decides which risks and decisions come back.
public enum RisksAudience: Hashable, Sendable {
    /// Sees their own team's log, shared or not.
    case engineeringManager(team: String)
    /// Sees only what has been shared or escalated, across teams.
    case headOfEngineering
}

public struct RisksOverview: Hashable, Sendable {
    public let audience: RisksAudience
    /// Highest level first, then the earliest review.
    public let risks: [Risk]
    /// Newest first.
    public let decisions: [Decision]

    public init(audience: RisksAudience, risks: [Risk], decisions: [Decision]) {
        self.audience = audience
        self.risks = risks
        self.decisions = decisions
    }
}

public enum RisksError: Error, Equatable, Sendable {
    case unavailable
    /// No such risk, or not one the viewer can see.
    case notFound
    /// The viewer can see it but this change is not theirs to make.
    case notAllowed
    /// What was entered can't be saved, such as an empty step.
    case invalid
}
