import EMCore
import Foundation

public struct Money: Hashable, Sendable {
    public let amount: Decimal
    public let currencyCode: String

    public init(_ amount: Decimal, currencyCode: String = "GBP") {
        self.amount = amount
        self.currencyCode = currencyCode
    }
}

/// A number with its unit, kept as a value so the UI formats it for the user's
/// language and region.
public enum FinanceMeasure: Hashable, Sendable {
    case money(Money)
    /// 0.9998 is 99.98%.
    case percent(Double, decimals: Int)
    case milliseconds(Int)
}

/// The line under a figure. The UI words each case in the user's language.
public enum FinanceNote: Hashable, Sendable {
    /// 0.48 is 48% above the average.
    case aboveAverage(Double)
    case average(Money)
    case monthRange(from: Date, to: Date)
    case budget(Money)
    case upFrom(Money)
    case downFrom(Money)
    case monthToDate
    case target(FinanceMeasure)
    case level
    case thisMonth
}

public struct FinanceFigure<Kind: Hashable & Sendable>: Identifiable, Hashable, Sendable {
    public let kind: Kind
    public let measure: FinanceMeasure
    public let note: FinanceNote
    public let tone: Tone
    public var id: Kind { kind }

    public init(kind: Kind, measure: FinanceMeasure, note: FinanceNote, tone: Tone) {
        self.kind = kind
        self.measure = measure
        self.note = note
        self.tone = tone
    }
}

public enum FinanceMetricKind: String, CaseIterable, Sendable {
    case yesterday, monthToDate, forecast, costPerThousandPayments, aiSpend
}

public enum RecordMetricKind: String, CaseIterable, Sendable {
    case costYesterday, monthToDate, uptime, responseP95, errorBudgetLeft
}

/// A cost this much above its average needs attention, and twice as much is urgent.
func costTone(average: Decimal, actual: Decimal) -> Tone {
    guard average > 0 else { return .neutral }
    let ratio = actual / average
    if ratio >= 2 { return .bad }
    if ratio >= Decimal(string: "1.25")! { return .warn }
    return .neutral
}

/// What each day cost, oldest first, ending yesterday.
public struct CostSeries: Hashable, Sendable {
    public let firstDay: Date
    public let costs: [Decimal]
    public let currencyCode: String

    public init(firstDay: Date, costs: [Decimal], currencyCode: String = "GBP") {
        self.firstDay = firstDay
        self.costs = costs
        self.currencyCode = currencyCode
    }

    public var lastDay: Date {
        Calendar.current.date(byAdding: .day, value: max(costs.count - 1, 0), to: firstDay) ?? firstDay
    }

    public var yesterday: Money { Money(costs.last ?? 0, currencyCode: currencyCode) }
    public var monthToDate: Money { Money(costs.reduce(0, +), currencyCode: currencyCode) }

    /// The average of every day before the last.
    public var average: Money {
        let before = costs.dropLast()
        guard !before.isEmpty else { return yesterday }
        return Money(before.reduce(0, +) / Decimal(before.count), currencyCode: currencyCode)
    }

    /// The last day, when it cost a quarter more than the average.
    public var spikeDay: Date? {
        costTone(average: average.amount, actual: yesterday.amount) == .neutral ? nil : lastDay
    }

    /// How far yesterday was above the average. 0.48 is 48% above.
    public var aboveAverage: Double {
        guard average.amount > 0 else { return 0 }
        return ((yesterday.amount / average.amount) as NSDecimalNumber).doubleValue - 1
    }

    /// If the rest of the month costs what the days so far did on average.
    public func forecast(daysInMonth: Int) -> Money {
        guard !costs.isEmpty else { return Money(0, currencyCode: currencyCode) }
        return Money(monthToDate.amount / Decimal(costs.count) * Decimal(daysInMonth), currencyCode: currencyCode)
    }
}

public struct ServiceCost: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let average: Money
    public let yesterday: Money
    public let monthToDate: Money

    public init(id: String, name: String, average: Money, yesterday: Money, monthToDate: Money) {
        self.id = id
        self.name = name
        self.average = average
        self.yesterday = yesterday
        self.monthToDate = monthToDate
    }

    public var tone: Tone { costTone(average: average.amount, actual: yesterday.amount) }
}

public struct Licence: Identifiable, Hashable, Sendable {
    public let id: String
    public let product: String
    public let yearly: Money
    public let renews: Date
    public let renewsIn: Duration

    public init(id: String, product: String, yearly: Money, renews: Date, renewsIn: Duration) {
        self.id = id
        self.product = product
        self.yearly = yearly
        self.renews = renews
        self.renewsIn = renewsIn
    }

    /// Renewing within two weeks needs attention.
    public var tone: Tone { renewsIn < .seconds(14 * 86400) ? .warn : .neutral }
}

public struct FinanceOverview: Hashable, Sendable {
    /// Any day in the month the figures are for.
    public let month: Date
    public let metrics: [FinanceFigure<FinanceMetricKind>]
    public let series: CostSeries
    /// Largest first.
    public let services: [ServiceCost]
    public let licences: [Licence]

    public init(
        month: Date, metrics: [FinanceFigure<FinanceMetricKind>], series: CostSeries, services: [ServiceCost], licences: [Licence]
    ) {
        self.month = month
        self.metrics = metrics
        self.series = series
        self.services = services
        self.licences = licences
    }
}

public enum FinanceError: Error, Equatable, Sendable {
    case notFound
    case unavailable
}
