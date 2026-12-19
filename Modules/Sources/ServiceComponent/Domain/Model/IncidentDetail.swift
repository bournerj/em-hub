import Foundation

public enum FollowUpStatus: Hashable, Sendable {
    case open(due: Date, isPastDue: Bool)
    case done
}

public struct FollowUp: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let owner: String
    public let status: FollowUpStatus

    public init(id: String, title: String, owner: String, status: FollowUpStatus) {
        self.id = id
        self.title = title
        self.owner = owner
        self.status = status
    }
}

/// Something in the planning areas that the incident review points to.
public enum LinkedWork: Hashable, Sendable {
    case risk(String)
    case work(key: String, title: String, isDone: Bool)
}

/// What the team learned from an incident.
public struct IncidentReview: Hashable, Sendable {
    public let summary: String
    public let ledBy: String
    public let service: String
    /// 0.18 is 18%.
    public let errorBudgetUsed: Double
    public let supportTickets: Int
    public let linked: [LinkedWork]

    public init(summary: String, ledBy: String, service: String, errorBudgetUsed: Double, supportTickets: Int, linked: [LinkedWork]) {
        self.summary = summary
        self.ledBy = ledBy
        self.service = service
        self.errorBudgetUsed = errorBudgetUsed
        self.supportTickets = supportTickets
        self.linked = linked
    }
}

public struct IncidentDetail: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let severity: Int
    public let isResolved: Bool
    public let started: Date
    public let ended: Date
    public let paymentsAffected: Int
    /// 0.03 is 3% of the period's payments.
    public let shareOfPeriod: Double
    public let timeline: [ActivityEntry]
    public let followUps: [FollowUp]
    public let review: IncidentReview

    public init(
        id: String, title: String, severity: Int, isResolved: Bool, started: Date, ended: Date,
        paymentsAffected: Int, shareOfPeriod: Double, timeline: [ActivityEntry], followUps: [FollowUp],
        review: IncidentReview
    ) {
        self.id = id
        self.title = title
        self.severity = severity
        self.isResolved = isResolved
        self.started = started
        self.ended = ended
        self.paymentsAffected = paymentsAffected
        self.shareOfPeriod = shareOfPeriod
        self.timeline = timeline
        self.followUps = followUps
        self.review = review
    }

    public var duration: Duration { .seconds(Int(ended.timeIntervalSince(started))) }

    public var actionsOpen: Int {
        followUps.filter { if case .open = $0.status { true } else { false } }.count
    }

    public var actionsPastDue: Int {
        followUps.filter { if case .open(_, true) = $0.status { true } else { false } }.count
    }
}
