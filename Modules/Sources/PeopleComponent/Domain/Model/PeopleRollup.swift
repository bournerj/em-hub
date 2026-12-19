import EMCore
import Foundation

public enum PeopleRollupFigureKind: String, CaseIterable, Sendable {
    case engineers, capacityNextFortnight, candidatesInPipeline, successionGaps
}

/// Headcount and skills for one team. There are no names here: this is the
/// Head of Engineering's rolled-up view, and people's records stay with their
/// engineering manager.
public struct TeamPeople: Identifiable, Hashable, Sendable {
    public let team: String
    public let size: Int
    public let openRoles: Int
    /// The team's specialisms, as named by the team.
    public let specialisms: [String]
    /// 0.82 is 82% of normal capacity next fortnight.
    public let capacity: Double
    public var id: String { team }

    public init(team: String, size: Int, openRoles: Int, specialisms: [String], capacity: Double) {
        self.team = team
        self.size = size
        self.openRoles = openRoles
        self.specialisms = specialisms
        self.capacity = capacity
    }

    /// Under three quarters of normal needs attention.
    public var capacityTone: Tone { capacity < 0.75 ? .warn : .neutral }
}

/// How many critical roles in a team have no successor named. A count, never
/// the roles' holders or the candidates.
public struct TeamSuccessionGaps: Identifiable, Hashable, Sendable {
    public let team: String
    public let count: Int
    public var id: String { team }

    public init(team: String, count: Int) {
        self.team = team
        self.count = count
    }
}

/// People across teams, as totals only.
public struct PeopleRollup: Hashable, Sendable {
    /// Alphabetical, never ranked.
    public let teams: [TeamPeople]
    /// Only teams with at least one gap.
    public let gaps: [TeamSuccessionGaps]
    public let candidatesInPipeline: Int
    public let candidatesAtOffer: Int
    /// Why capacity is down, as HR words it, such as "Christmas leave".
    public let capacityReason: String?

    public init(
        teams: [TeamPeople], gaps: [TeamSuccessionGaps], candidatesInPipeline: Int, candidatesAtOffer: Int,
        capacityReason: String?
    ) {
        self.teams = teams
        self.gaps = gaps
        self.candidatesInPipeline = candidatesInPipeline
        self.candidatesAtOffer = candidatesAtOffer
        self.capacityReason = capacityReason
    }

    public var engineers: Int { teams.reduce(0) { $0 + $1.size } }
    public var openRoles: Int { teams.reduce(0) { $0 + $1.openRoles } }
    public var successionGaps: Int { gaps.reduce(0) { $0 + $1.count } }

    /// Team capacities weighted by team size.
    public var capacity: Double {
        guard engineers > 0 else { return 0 }
        return teams.reduce(0) { $0 + $1.capacity * Double($1.size) } / Double(engineers)
    }

    public var capacityTone: Tone { capacityReason != nil || capacity < 0.75 ? .warn : .neutral }
}
