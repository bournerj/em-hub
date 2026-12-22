import EMCore
import FinanceComponent
import Foundation
import Testing

@testable import FinanceUI

/// Checks that the catalog and the typed keys agree, and that values are
/// formatted the way the design shows them.
struct FinanceStringsTests {
    private let december16 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 16))!
    private let december1 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 1))!

    @Test func amountsReadLikeTheDesign() {
        #expect(Money(1940).text == "£1,940")
        #expect(Money(Decimal(string: "1.84")!).text == "£1.84")
        #expect(FinanceMeasure.percent(0.9998, decimals: 2).text == "99.98%")
        #expect(FinanceMeasure.milliseconds(180).text == "180 ms")
    }

    @Test func notesAreWorded() {
        #expect(FinanceNote.aboveAverage(0.48).text == "48% above average")
        #expect(FinanceNote.average(Money(240)).text == "Average £240")
        #expect(FinanceNote.monthRange(from: december1, to: december16).text == "1 to 16 December")
        #expect(FinanceNote.budget(Money(41_000)).text == "Budget £41,000")
        #expect(FinanceNote.downFrom(Money(Decimal(string: "1.96")!)).text == "Down from £1.96")
        #expect(FinanceNote.target(.percent(0.999, decimals: 1)).text == "Target 99.9%")
    }

    private func trend(_ current: Decimal, sameDays: Decimal?) -> CostTrend {
        let november = Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: 1))!
        return CostTrend(
            months: [
                MonthCost(month: november, total: Money(30_000), days: 30, isPartial: false),
                MonthCost(month: december1, total: Money(current), days: 16, isPartial: true),
            ],
            sameDaysLastMonth: sameDays.map { Money($0) }
        )
    }

    @Test func theMonthlyChartSaysHowThisMonthCompares() {
        #expect(trend(16_480, sameDays: 16_000).endLabel == "December so far: £16,480, 3% more than the same days last month")
        #expect(trend(15_200, sameDays: 16_000).endLabel == "December so far: £15,200, 5% less than the same days last month")
        #expect(trend(16_010, sameDays: 16_000).endLabel == "December so far: £16,010, about the same as the same days last month")
        #expect(trend(16_000, sameDays: nil).endLabel == "December so far: £16,000")
    }

    @Test func theMonthlyChartIsLabelledAndSummarisedForVoiceOver() {
        let trend = trend(16_480, sameDays: 16_000)
        #expect(trend.startLabel == "Nov")
        #expect(trend.values == [30_000, 16_480])
        #expect(trend.summary == "Cost for each month from November to December, oldest first. \(trend.endLabel)")
    }

    @Test func aSpikeIsDescribedOnTheChart() {
        let series = CostSeries(firstDay: december1, costs: [1300, 1300, 1300, 1940])
        // lastDay is three days after the first.
        #expect(series.endLabel.hasSuffix("£1,940 spike"))
        #expect(series.summary.contains("spike"))
        #expect(series.values == [1300, 1300, 1300, 1940])
    }

    @Test func aSteadyChartEndsOnItsLastDate() {
        let series = CostSeries(firstDay: december1, costs: [1300, 1300, 1310])
        #expect(series.summary.hasPrefix("Daily cost steady near £1,300"))
        #expect(!series.summary.contains("spike"))
    }

    @Test func countsUseTheRightPluralForm() {
        #expect(String(localized: FinanceStrings.metaServices(1)) == "Largest, yesterday")
        #expect(String(localized: FinanceStrings.metaServices(3)) == "3 largest, yesterday")
    }

    @Test func everyMetricHasATitle() {
        for kind in FinanceMetricKind.allCases { #expect(!String(localized: kind.title).contains("metric.")) }
        for kind in RecordMetricKind.allCases { #expect(!String(localized: kind.title).contains("metric.")) }
    }
}

struct ChartToneTests {
    @Test func onlyASpikeMarksTheLastBar() {
        #expect(CostSeries(firstDay: .now, costs: [100, 100, 100, 400]).endTone == .bad)
        #expect(CostSeries(firstDay: .now, costs: [100, 100, 100, 100]).endTone == .neutral)
    }
}
