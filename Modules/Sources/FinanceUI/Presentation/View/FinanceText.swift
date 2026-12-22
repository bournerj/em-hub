import DesignSystem
import EMCore
import FinanceComponent
import Foundation

// Turns domain values into text for the screen, in the user's language.
// Amounts, numbers and dates use Foundation's format styles, so they follow
// the user's region.

extension Tone {
    var designTone: DSTone {
        switch self {
        case .neutral: .neutral
        case .good: .good
        case .warn: .warn
        case .bad: .bad
        }
    }
}

extension Date {
    /// "16 Dec".
    var shortDateText: String { formatted(.dateTime.day().month(.abbreviated)) }
    /// "16 December".
    var longDateText: String { formatted(.dateTime.day().month(.wide)) }
    /// "16".
    var dayText: String { formatted(.dateTime.day()) }
    /// "December".
    var monthText: String { formatted(.dateTime.month(.wide)) }
    /// "02:00".
    var timeText: String { formatted(.dateTime.hour().minute()) }
}

extension Money {
    /// "£1,940", or "£1.84" when it is under ten, where the pence matter.
    var text: String {
        amount.formatted(.currency(code: currencyCode).precision(.fractionLength(amount >= 10 ? 0 : 2)))
    }
}

extension FinanceMeasure {
    var text: String {
        switch self {
        case .money(let money): money.text
        case .percent(let value, let decimals): value.formatted(.percent.precision(.fractionLength(decimals)))
        case .milliseconds(let value): String(localized: FinanceStrings.unitMilliseconds(value.formatted()))
        }
    }
}

extension FinanceMetricKind {
    var title: LocalizedStringResource {
        switch self {
        case .yesterday: FinanceStrings.metricYesterday
        case .monthToDate: FinanceStrings.metricMonthToDate
        case .forecast: FinanceStrings.metricForecast
        case .costPerThousandPayments: FinanceStrings.metricCostPerThousandPayments
        case .aiSpend: FinanceStrings.metricAiSpend
        }
    }
}

extension RecordMetricKind {
    var title: LocalizedStringResource {
        switch self {
        case .costYesterday: FinanceStrings.recordCostYesterday
        case .monthToDate: FinanceStrings.metricMonthToDate
        case .uptime: FinanceStrings.recordUptime
        case .responseP95: FinanceStrings.recordResponseP95
        case .errorBudgetLeft: FinanceStrings.recordErrorBudgetLeft
        }
    }
}

extension FinanceNote {
    var text: String {
        switch self {
        case .aboveAverage(let value):
            String(localized: FinanceStrings.noteAboveAverage(value.formatted(.percent.precision(.fractionLength(0)))))
        case .average(let money): String(localized: FinanceStrings.noteAverage(money.text))
        case .monthRange(let from, let to): String(localized: FinanceStrings.noteMonthRange(from.dayText, to.longDateText))
        case .budget(let money): String(localized: FinanceStrings.noteBudget(money.text))
        case .upFrom(let money): String(localized: FinanceStrings.noteUpFrom(money.text))
        case .downFrom(let money): String(localized: FinanceStrings.noteDownFrom(money.text))
        case .monthToDate: String(localized: FinanceStrings.noteMonthToDate)
        case .target(let measure): String(localized: FinanceStrings.noteTarget(measure.text))
        case .level: String(localized: FinanceStrings.noteLevel)
        case .thisMonth: String(localized: FinanceStrings.noteThisMonth)
        }
    }
}

extension CostSeries {
    var values: [Double] { costs.map { ($0 as NSDecimalNumber).doubleValue } }

    var summary: String {
        if let spike = spikeDay {
            String(localized: FinanceStrings.chartSummarySpike(average.text, spike.longDateText))
        } else {
            String(localized: FinanceStrings.chartSummarySteady(average.text))
        }
    }

    /// The last bar is marked when it is a spike.
    var endTone: DSTone { spikeDay == nil ? .neutral : .bad }

    /// The label under the last bar.
    var endLabel: String {
        if let spike = spikeDay { String(localized: FinanceStrings.chartSpikeTotal(spike.shortDateText, yesterday.text)) }
        else { lastDay.shortDateText }
    }

    var recordEndLabel: String {
        if let spike = spikeDay { String(localized: FinanceStrings.chartSpike(spike.shortDateText)) }
        else { lastDay.shortDateText }
    }

    var recordTitle: String {
        String(localized: FinanceStrings.chartRecordTitle(firstDay.dayText, lastDay.longDateText))
    }
}

extension CostEvent {
    var timeText: String { String(localized: FinanceStrings.eventTime(time.shortDateText, time.timeText)) }
}

// MARK: Head of Engineering

private func percentText(_ value: Double) -> String {
    abs(value).formatted(.percent.precision(.fractionLength(0)))
}

extension FinanceRollupFigureKind {
    var title: LocalizedStringResource {
        switch self {
        case .monthToDate: FinanceStrings.metricMonthToDate
        case .forecast: FinanceStrings.metricForecast
        case .budget: FinanceStrings.metricBudget
        case .spikes: FinanceStrings.metricSpikes
        }
    }
}

extension FinanceRollup {
    func value(for kind: FinanceRollupFigureKind) -> String {
        switch kind {
        case .monthToDate: monthToDate.text
        case .forecast: forecast.text
        case .budget: budget.text
        case .spikes: spikes.count.formatted()
        }
    }

    func note(for kind: FinanceRollupFigureKind) -> String {
        switch kind {
        case .monthToDate: String(localized: FinanceStrings.noteMonthRange("1", through.longDateText))
        case .forecast:
            if difference > 0.005 { String(localized: FinanceStrings.noteOverBudget(percentText(difference))) }
            else if difference < -0.005 { String(localized: FinanceStrings.noteUnderBudget(percentText(difference))) }
            else { String(localized: FinanceStrings.noteOnBudget) }
        case .budget: String(localized: FinanceStrings.noteMonthName(month.monthText))
        case .spikes: String(localized: FinanceStrings.noteExplained(explainedSpikes))
        }
    }

    func tone(for kind: FinanceRollupFigureKind) -> Tone {
        switch kind {
        case .forecast: forecastTone
        case .spikes: spikesTone
        case .monthToDate, .budget: .neutral
        }
    }
}

extension TeamSpend {
    /// "3% over", "1% under" or "On budget".
    var differenceText: String {
        if difference > 0.005 { String(localized: FinanceStrings.differenceOver(percentText(difference))) }
        else if difference < -0.005 { String(localized: FinanceStrings.differenceUnder(percentText(difference))) }
        else { String(localized: FinanceStrings.differenceLevel) }
    }
}

extension TeamSpike {
    /// "ledger-service, 16 Dec".
    var title: String { String(localized: FinanceStrings.spikeLine(service, date.shortDateText)) }
    /// "+155%".
    var aboveAverageText: String { aboveAverage.formatted(.percent.precision(.fractionLength(0)).sign(strategy: .always(includingZero: false))) }

    var explanationText: String {
        switch explanation {
        case .notYet: String(localized: FinanceStrings.spikeNotYet)
        case .reason(let text): text
        }
    }
}

extension CostTrend {
    var values: [Double] { months.map { ($0.total.amount as NSDecimalNumber).doubleValue } }

    /// The label under the last bar: the month so far against the same days last month.
    var endLabel: String {
        guard let current else { return "" }
        let month = current.month.monthText
        guard let change else { return String(localized: FinanceStrings.trendEndNoComparison(month, current.total.text)) }
        let rounded = Int((abs(change) * 100).rounded())
        if rounded == 0 { return String(localized: FinanceStrings.trendEndSame(month, current.total.text)) }
        let percent = (Double(rounded) / 100).formatted(.percent.precision(.fractionLength(0)))
        return change > 0
            ? String(localized: FinanceStrings.trendEndMore(month, current.total.text, percent))
            : String(localized: FinanceStrings.trendEndLess(month, current.total.text, percent))
    }

    var startLabel: String { months.first.map { $0.month.formatted(.dateTime.month(.abbreviated)) } ?? "" }

    var summary: String {
        String(localized: FinanceStrings.trendSummary(
            months.first?.month.monthText ?? "", months.last?.month.monthText ?? "", endLabel
        ))
    }
}
