import EMCore
import Foundation

/// A number or date, kept as a value so the UI formats it for the user's
/// language and region.
public enum PeopleMeasure: Hashable, Sendable {
    case count(Int)
    /// 0.81 is 81%.
    case percent(Double)
    case months(Int)
    case days(Int)
    case date(Date)
}

public enum ReviewKind: Hashable, Sendable {
    case probation
}

/// The line under a figure. The UI words each case in the user's language.
public enum PeopleNote: Hashable, Sendable {
    case openRoles(Int)
    /// The holiday or event that cuts capacity, as named in the source, such as "Christmas".
    case holiday(String)
    case atInterview
    case review(ReviewKind, due: Date)
    /// The parts of the system only one person knows.
    case knowledgeAreas([String])
    case none
    case joined(Date)
    case writeUpNotStarted
    case writeUpStarted
    /// How long ago, such as three weeks.
    case ago(Duration)
    case noLeaveBooked
    case leaveBooked(days: Int)
}

public struct PeopleFigure<Kind: Hashable & Sendable>: Identifiable, Hashable, Sendable {
    public let kind: Kind
    public let measure: PeopleMeasure
    public let note: PeopleNote
    public let tone: Tone
    public var id: Kind { kind }

    public init(kind: Kind, measure: PeopleMeasure, note: PeopleNote, tone: Tone) {
        self.kind = kind
        self.measure = measure
        self.note = note
        self.tone = tone
    }
}

public enum PeopleMetricKind: String, CaseIterable, Sendable {
    case teamSize, capacityNextSprint, hiring, reviewsDue, singlePointsOfKnowledge
}

public enum PersonMetricKind: String, CaseIterable, Sendable {
    case inTheTeam, probationReview, lastOneToOne, leaveLeft
}

public struct LeavePeriod: Hashable, Sendable {
    public let start: Date
    public let end: Date

    public init(start: Date, end: Date) {
        self.start = start
        self.end = end
    }
}

/// One row of the team table.
public struct PersonSummary: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let role: String
    public let specialism: String
    public let growthGoal: String
    public let lastOneToOne: Date
    /// How long ago the last 1:1 was.
    public let sinceLastOneToOne: Duration
    public let leave: LeavePeriod?

    public init(
        id: String, name: String, role: String, specialism: String, growthGoal: String,
        lastOneToOne: Date, sinceLastOneToOne: Duration, leave: LeavePeriod?
    ) {
        self.id = id
        self.name = name
        self.role = role
        self.specialism = specialism
        self.growthGoal = growthGoal
        self.lastOneToOne = lastOneToOne
        self.sinceLastOneToOne = sinceLastOneToOne
        self.leave = leave
    }

    /// More than two weeks since the last 1:1 needs attention.
    public var oneToOneTone: Tone { sinceLastOneToOne > .seconds(14 * 86400) ? .warn : .neutral }
}

public enum Readiness: Hashable, Sendable {
    /// Ready within this many months.
    case ready(months: ClosedRange<Int>)
    case gap
}

public struct SuccessionRole: Identifiable, Hashable, Sendable {
    public let id: String
    public let role: String
    /// Nil when nobody is named.
    public let successor: String?
    public let readiness: Readiness

    public init(id: String, role: String, successor: String?, readiness: Readiness) {
        self.id = id
        self.role = role
        self.successor = successor
        self.readiness = readiness
    }

    public var isGap: Bool { successor == nil || readiness == .gap }
}

public enum HiringStageKind: CaseIterable, Hashable, Sendable {
    case screening, interview, offer
}

public struct HiringStage: Identifiable, Hashable, Sendable {
    public let kind: HiringStageKind
    public let candidates: Int
    public var id: HiringStageKind { kind }

    public init(kind: HiringStageKind, candidates: Int) {
        self.kind = kind
        self.candidates = candidates
    }
}

public struct PeopleOverview: Hashable, Sendable {
    public let metrics: [PeopleFigure<PeopleMetricKind>]
    public let people: [PersonSummary]
    public let succession: [SuccessionRole]
    public let openRoles: Int
    public let hiring: [HiringStage]

    public init(
        metrics: [PeopleFigure<PeopleMetricKind>], people: [PersonSummary], succession: [SuccessionRole],
        openRoles: Int, hiring: [HiringStage]
    ) {
        self.metrics = metrics
        self.people = people
        self.succession = succession
        self.openRoles = openRoles
        self.hiring = hiring
    }
}

/// Who is looking. Personal information is only for a team's own engineering manager;
/// the Head of Engineering gets rolled-up gaps with no names.
public enum PeopleAudience: Hashable, Sendable {
    /// Sees the people in their own team, and nobody else's.
    case engineeringManager(team: String)
    case headOfEngineering
}

public enum PeopleError: Error, Equatable, Sendable {
    case notFound
    case unavailable
    /// The viewer may not see personal information.
    case notPermitted
}
