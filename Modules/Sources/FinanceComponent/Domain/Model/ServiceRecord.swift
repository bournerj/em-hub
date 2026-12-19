import EMCore
import Foundation

/// One resource's cost yesterday against its average.
public struct CostDriver: Identifiable, Hashable, Sendable {
    public let id: String
    public let resource: String
    public let average: Money
    public let yesterday: Money

    public init(id: String, resource: String, average: Money, yesterday: Money) {
        self.id = id
        self.resource = resource
        self.average = average
        self.yesterday = yesterday
    }

    public var tone: Tone { costTone(average: average.amount, actual: yesterday.amount) }
}

/// Something that changed around the time of a spike.
public struct CostEvent: Identifiable, Hashable, Sendable {
    public let id: String
    public let time: Date
    public let text: String

    public init(id: String, time: Date, text: String) {
        self.id = id
        self.time = time
        self.text = text
    }
}

/// One service's cost and health.
public struct ServiceRecord: Hashable, Sendable {
    public let id: String
    public let name: String
    /// The team that owns it.
    public let team: String
    public let metrics: [FinanceFigure<RecordMetricKind>]
    public let series: CostSeries
    /// What drove a spike. Empty when there is none.
    public let drivers: [CostDriver]
    public let events: [CostEvent]

    public init(
        id: String, name: String, team: String, metrics: [FinanceFigure<RecordMetricKind>], series: CostSeries,
        drivers: [CostDriver], events: [CostEvent]
    ) {
        self.id = id
        self.name = name
        self.team = team
        self.metrics = metrics
        self.series = series
        self.drivers = drivers
        self.events = events
    }
}
