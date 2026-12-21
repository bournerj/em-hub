import EMCore
import Foundation

public enum GoalStatus: Hashable, Sendable {
    case notStarted, onTrack, due, done
}

public struct GrowthGoal: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let by: Date
    public let status: GoalStatus

    public init(id: String, title: String, by: Date, status: GoalStatus) {
        self.id = id
        self.title = title
        self.by = by
        self.status = status
    }

    public var tone: Tone {
        switch status {
        case .due: .warn
        case .onTrack, .done: .good
        case .notStarted: .neutral
        }
    }
}

public struct OneToOneNote: Identifiable, Hashable, Sendable {
    public let id: String
    public let text: String
    public let date: Date

    public init(id: String, text: String, date: Date) {
        self.id = id
        self.text = text
        self.date = date
    }
}

public enum WorkStatus: Hashable, Sendable {
    case inProgress
    case waiting(Duration)
}

public struct CurrentWork: Identifiable, Hashable, Sendable {
    public let id: String
    /// What it is, as the tracker words it, such as "PAY-495 New address form".
    public let title: String
    public let status: WorkStatus

    public init(id: String, title: String, status: WorkStatus) {
        self.id = id
        self.title = title
        self.status = status
    }

    /// Waiting three days or more needs attention.
    public var tone: Tone {
        if case .waiting(let age) = status, age >= .seconds(3 * 86400) { .warn } else { .neutral }
    }
}

public struct OpenAction: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let due: Date?

    public init(id: String, title: String, due: Date?) {
        self.id = id
        self.title = title
        self.due = due
    }
}

public enum SuccessionStanding: Hashable, Sendable {
    case notNamed
    /// Named as successor for this critical role.
    case successor(forRole: String)
}

public struct ProbationReview: Hashable, Sendable {
    public let due: Date
    public let writeUpStarted: Bool

    public init(due: Date, writeUpStarted: Bool) {
        self.due = due
        self.writeUpStarted = writeUpStarted
    }
}

/// Everything about one person. Only their own engineering manager can load this.
public struct Person: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    /// The team they are in. Only that team's engineering manager may see this record.
    public let team: String
    public let firstName: String
    public let role: String
    /// Their GitHub handle, without the @.
    public let handle: String
    public let specialism: String
    public let alsoKnows: [String]
    public let joined: Date
    public let monthsInTeam: Int
    public let probation: ProbationReview?
    public let lastOneToOne: Date
    public let sinceLastOneToOne: Duration
    public let leave: LeavePeriod?
    public let leaveDaysLeft: Int
    public let leaveDaysBooked: Int
    public let growthPlanAgreed: Date
    public let growthPlan: [GrowthGoal]
    public let notes: [OneToOneNote]
    public let work: [CurrentWork]
    public let summary: String
    public let onCallFrom: Date?
    public let succession: SuccessionStanding
    public let actions: [OpenAction]

    public init(
        id: String, name: String, team: String, firstName: String, role: String, handle: String, specialism: String,
        alsoKnows: [String], joined: Date, monthsInTeam: Int, probation: ProbationReview?,
        lastOneToOne: Date, sinceLastOneToOne: Duration, leave: LeavePeriod?, leaveDaysLeft: Int, leaveDaysBooked: Int,
        growthPlanAgreed: Date, growthPlan: [GrowthGoal], notes: [OneToOneNote], work: [CurrentWork],
        summary: String, onCallFrom: Date?, succession: SuccessionStanding, actions: [OpenAction]
    ) {
        self.id = id
        self.name = name
        self.team = team
        self.firstName = firstName
        self.role = role
        self.handle = handle
        self.specialism = specialism
        self.alsoKnows = alsoKnows
        self.joined = joined
        self.monthsInTeam = monthsInTeam
        self.probation = probation
        self.lastOneToOne = lastOneToOne
        self.sinceLastOneToOne = sinceLastOneToOne
        self.leave = leave
        self.leaveDaysLeft = leaveDaysLeft
        self.leaveDaysBooked = leaveDaysBooked
        self.growthPlanAgreed = growthPlanAgreed
        self.growthPlan = growthPlan
        self.notes = notes
        self.work = work
        self.summary = summary
        self.onCallFrom = onCallFrom
        self.succession = succession
        self.actions = actions
    }

    public var summaryRow: PersonSummary {
        PersonSummary(
            id: id, name: name, role: role, specialism: specialism,
            growthGoal: growthPlan.first { $0.status != .done }?.title ?? growthPlan.first?.title ?? "",
            lastOneToOne: lastOneToOne, sinceLastOneToOne: sinceLastOneToOne, leave: leave
        )
    }

    /// More than two weeks since the last 1:1 needs attention.
    public var oneToOneTone: Tone { sinceLastOneToOne > .seconds(14 * 86400) ? .warn : .neutral }

    public var metrics: [PeopleFigure<PersonMetricKind>] {
        var figures: [PeopleFigure<PersonMetricKind>] = [
            .init(kind: .inTheTeam, measure: .months(monthsInTeam), note: .joined(joined), tone: .neutral),
        ]
        if let probation {
            figures.append(.init(
                kind: .probationReview, measure: .date(probation.due),
                note: probation.writeUpStarted ? .writeUpStarted : .writeUpNotStarted,
                tone: probation.writeUpStarted ? .neutral : .warn
            ))
        }
        figures.append(.init(kind: .lastOneToOne, measure: .date(lastOneToOne), note: .ago(sinceLastOneToOne), tone: oneToOneTone))
        figures.append(.init(
            kind: .leaveLeft, measure: .days(leaveDaysLeft),
            note: leaveDaysBooked == 0 ? .noLeaveBooked : .leaveBooked(days: leaveDaysBooked), tone: .neutral
        ))
        return figures
    }
}
