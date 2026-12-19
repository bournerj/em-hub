import EMCore
import Foundation

public enum FinanceRollupFigureKind: String, CaseIterable, Sendable {
    case monthToDate, forecast, budget, spikes
}

/// What a team spends, against what it planned to.
public struct TeamSpend: Identifiable, Hashable, Sendable {
    public let team: String
    public let monthToDate: Money
    public let forecast: Money
    public let budget: Money
    public var id: String { team }

    public init(team: String, monthToDate: Money, forecast: Money, budget: Money) {
        self.team = team
        self.monthToDate = monthToDate
        self.forecast = forecast
        self.budget = budget
    }

    /// How far the forecast is from the budget: 0.03 is 3% over, -0.01 is 1% under.
    public var difference: Double {
        guard budget.amount != 0 else { return 0 }
        return Double(truncating: ((forecast.amount - budget.amount) / budget.amount) as NSDecimalNumber)
    }

    /// Over budget needs attention; at or under is good.
    public var tone: Tone { difference > 0.005 ? .warn : .good }
}

public enum SpikeExplanation: Hashable, Sendable {
    case notYet
    /// The reason, as the team wrote it.
    case reason(String)
}

public struct TeamSpike: Identifiable, Hashable, Sendable {
    public let id: String
    /// The service or job that spiked, as named in the cloud bill.
    public let service: String
    public let team: String
    public let date: Date
    /// How far above the usual daily cost: 1.55 is 155% above.
    public let aboveAverage: Double
    public let explanation: SpikeExplanation

    public init(id: String, service: String, team: String, date: Date, aboveAverage: Double, explanation: SpikeExplanation) {
        self.id = id
        self.service = service
        self.team = team
        self.date = date
        self.aboveAverage = aboveAverage
        self.explanation = explanation
    }

    public var isExplained: Bool { explanation != .notYet }
    /// An unexplained spike is urgent.
    public var tone: Tone { !isExplained ? .bad : .neutral }
}

/// Running costs across teams, for the Head of Engineering. Shared services
/// count once, under their owner.
public struct FinanceRollup: Hashable, Sendable {
    /// Any day of the month the figures are for.
    public let month: Date
    /// The last day that has costs.
    public let through: Date
    /// Alphabetical, never ranked.
    public let teams: [TeamSpend]
    /// Newest first.
    public let spikes: [TeamSpike]

    public init(month: Date, through: Date, teams: [TeamSpend], spikes: [TeamSpike]) {
        self.month = month
        self.through = through
        self.teams = teams
        self.spikes = spikes
    }

    private func total(_ keyPath: KeyPath<TeamSpend, Money>) -> Money {
        Money(teams.reduce(Decimal.zero) { $0 + $1[keyPath: keyPath].amount }, currencyCode: teams.first?[keyPath: keyPath].currencyCode ?? "GBP")
    }

    public var monthToDate: Money { total(\.monthToDate) }
    public var forecast: Money { total(\.forecast) }
    public var budget: Money { total(\.budget) }
    public var explainedSpikes: Int { spikes.filter(\.isExplained).count }

    /// The forecast against the budget, as for a team.
    public var difference: Double {
        TeamSpend(team: "", monthToDate: monthToDate, forecast: forecast, budget: budget).difference
    }

    public var forecastTone: Tone { difference > 0.005 ? .warn : .good }
    public var spikesTone: Tone { explainedSpikes < spikes.count ? .warn : .good }
}
