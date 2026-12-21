import EMCore
import Foundation

public enum ServiceRollupFigureKind: String, CaseIterable, Sendable {
    case ticketsWithinSla, majorIncidents, webUptime, crashFreeSessions
}

/// The line under a rolled-up figure. The UI words each case.
public enum ServiceRollupNote: Hashable, Sendable {
    case onTarget
    case target(ServiceMeasure)
    case downFrom(Int)
}

public struct ServiceRollupFigure: Identifiable, Hashable, Sendable {
    public let kind: ServiceRollupFigureKind
    public let measure: ServiceMeasure
    public let note: ServiceRollupNote
    public let tone: Tone
    public var id: ServiceRollupFigureKind { kind }

    public init(kind: ServiceRollupFigureKind, measure: ServiceMeasure, note: ServiceRollupNote, tone: Tone) {
        self.kind = kind
        self.measure = measure
        self.note = note
        self.tone = tone
    }
}

/// How one team's services have done over the last 30 days.
public struct TeamService: Identifiable, Hashable, Sendable {
    public let team: String
    /// 0.97 is 97% of tickets within their SLA.
    public let withinSla: Double
    /// 0.9993 is 99.93% uptime.
    public let uptime: Double
    /// 0.71 is 71% of the error budget left.
    public let errorBudgetLeft: Double
    public let outOfHoursPages: Int
    public var id: String { team }

    public init(team: String, withinSla: Double, uptime: Double, errorBudgetLeft: Double, outOfHoursPages: Int) {
        self.team = team
        self.withinSla = withinSla
        self.uptime = uptime
        self.errorBudgetLeft = errorBudgetLeft
        self.outOfHoursPages = outOfHoursPages
    }

    /// Missing the website uptime target needs attention.
    public var uptimeTone: Tone { uptime >= UptimeHistory.webTarget ? .neutral : .warn }
    /// Under 95% within SLA needs attention.
    public var slaTone: Tone { withinSla < 0.95 ? .warn : .neutral }
    /// Under 30% of the error budget left needs attention.
    public var budgetTone: Tone { errorBudgetLeft < UptimeHistory.lowErrorBudget ? .warn : .neutral }
    /// Five or more pages out of hours needs attention.
    public var pagesTone: Tone { outOfHoursPages >= 5 ? .warn : .neutral }
}

public struct TeamIncident: Identifiable, Hashable, Sendable {
    public let incident: IncidentSummary
    public let team: String
    public var id: String { incident.id }

    public init(incident: IncidentSummary, team: String) {
        self.incident = incident
        self.team = team
    }

    public var actionsTone: Tone { incident.actionsOpen > 0 ? .warn : .neutral }
}

/// Service health across teams, for the Head of Engineering.
public struct ServiceRollup: Hashable, Sendable {
    public let figures: [ServiceRollupFigure]
    /// Alphabetical, never ranked.
    public let teams: [TeamService]
    /// Severity 1 and 2, newest first.
    public let incidents: [TeamIncident]

    public init(figures: [ServiceRollupFigure], teams: [TeamService], incidents: [TeamIncident]) {
        self.figures = figures
        self.teams = teams
        self.incidents = incidents
    }
}

extension ServiceRollup {
    /// The same rollup with each team's uptime and error budget worked out from
    /// its kept history, and the organisation's uptime as the average of the
    /// teams', so none of them can disagree. A team with no history keeps its figures.
    func withUptime(_ historyByTeam: [String: UptimeHistory]) -> ServiceRollup {
        let updated = teams.map { team in
            let history = historyByTeam[team.team]
            return TeamService(
                team: team.team, withinSla: team.withinSla, uptime: history?.uptime ?? team.uptime,
                errorBudgetLeft: history?.errorBudgetLeft ?? team.errorBudgetLeft, outOfHoursPages: team.outOfHoursPages
            )
        }
        let overall = updated.isEmpty ? 1 : updated.map(\.uptime).reduce(0, +) / Double(updated.count)
        let figures = figures.map { figure in
            guard figure.kind == .webUptime else { return figure }
            return ServiceRollupFigure(
                kind: .webUptime, measure: .percent(overall, decimals: 2), note: figure.note,
                tone: overall >= UptimeHistory.webTarget ? .good : .warn
            )
        }
        return ServiceRollup(figures: figures, teams: updated, incidents: incidents)
    }
}
