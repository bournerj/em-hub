import Foundation
import LocalStore
import Testing

@testable import FinanceComponent

/// 17 December 2026, midday. Yesterday, the last day with a cost, is the 16th.
private let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

private func day(_ day: Int, month: Int = 12) -> Date {
    Calendar.current.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
}

private func repository(_ database: LocalDatabase, now: Date = december17) -> LocalFinanceRepository {
    LocalFinanceRepository(database: database, delay: .zero, now: { now })
}

struct LocalFinanceRepositoryTests {
    @Test func theFirstLoadLooksLikeTheMadeUpData() async throws {
        let overview = try await repository(try LocalDatabase()).overview()
        #expect(overview.withTrend(nil) == SampleFinanceData.overview(now: december17))
        #expect(overview.trend != nil)
    }

    @Test func eachDayIsKeptAsAMeasurement() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        let points = try await MeasurementStore(database: database).series(
            metric: "cost.daily", scope: "total", from: "2026-12-01", through: "2026-12-31"
        )
        #expect(points.count == 16)
        #expect(points.first?.period == "2026-12-01")
        #expect(points.last?.period == "2026-12-16")
        #expect(points.last?.value == 1940)
        #expect(points.first?.value == 1290)
    }

    @Test func everyServiceHasItsOwnHistory() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        let scopes = try await MeasurementStore(database: database).scopes(metric: "cost.daily")
        #expect(scopes == ["service:checkout-web", "service:ledger-service", "service:payments-api", "total"])
    }

    @Test func aServiceRecordDrawsItsChartFromItsHistory() async throws {
        let record = try await repository(try LocalDatabase()).serviceRecord(id: "ledger-service")
        #expect(record == SampleFinanceData.records(now: december17).first { $0.id == "ledger-service" })
        #expect(record.series.costs.last == 612)
    }

    @Test func loadingAgainTheSameDayAddsNothingAndKeepsTheFigures() async throws {
        let database = try LocalDatabase()
        let repository = repository(database)
        let first = try await repository.overview()
        let second = try await repository.overview()
        #expect(first == second)
        #expect(try await MeasurementStore(database: database).series(
            metric: "cost.daily", scope: "total", from: "2026-12-01", through: "2026-12-31"
        ).count == 16)
    }

    @Test func theNextDayAddsOneOrdinaryDayAndYesterdaysSpikeStaysInHistory() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        let next = try await repository(database, now: day(18)).overview()
        #expect(next.series.costs.count == 17)
        #expect(next.series.costs[15] == 1940)
        // Day 17 is an ordinary day, not another spike.
        #expect(next.series.costs[16] == SampleFinanceData.totalProfile.ordinary(day: 17))
        #expect(next.series.spikeDay == nil)
    }

    @Test func daysMissedWhileTheAppWasNotOpenAreFilledIn() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        let later = try await repository(database, now: day(22)).overview()
        #expect(later.series.costs.count == 21)
        #expect(later.series.firstDay == Calendar.current.startOfDay(for: day(1)))
    }

    @Test func aNewMonthStartsAFreshSeriesAndKeepsTheOldOne() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        let january = Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 3, hour: 12))!
        let overview = try await repository(database, now: january).overview()
        #expect(overview.series.costs.count == 2)
        #expect(overview.series.firstDay == Calendar.current.startOfDay(for: Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 1))!))
        let store = MeasurementStore(database: database)
        #expect(try await store.series(metric: "cost.daily", scope: "total", from: "2026-12-01", through: "2026-12-31").count == 16)
        #expect(try await store.series(metric: "cost.daily", scope: "total", from: "2027-01-01").count == 2)
    }

    @Test func aChangedFigureInTheDatabaseIsWhatTheScreenShows() async throws {
        let database = try LocalDatabase()
        let repository = repository(database)
        _ = try await repository.overview()
        try await MeasurementStore(database: database).record([
            MeasurementPoint(metric: "cost.daily", scope: "total", period: "2026-12-16", value: 1300.5, asOf: december17),
        ])
        let overview = try await repository.overview()
        #expect(overview.series.costs.last == Decimal(string: "1300.5"))
        #expect(overview.series.spikeDay == nil)
    }

    @Test func anUnknownServiceIsNotFound() async throws {
        let repository = repository(try LocalDatabase())
        await #expect(throws: FinanceRepositoryError.notFound) { try await repository.serviceRecord(id: "nope") }
    }

    @Test func reportsUnavailableWhenTheTableCannotBeSetUp() async throws {
        let database = try LocalDatabase()
        try await database.execute("CREATE TABLE measurements (x TEXT)")
        let repository = repository(database)
        await #expect(throws: FinanceRepositoryError.unavailable) { try await repository.overview() }
        await #expect(throws: FinanceRepositoryError.unavailable) { try await repository.serviceRecord(id: "ledger-service") }
    }

    @Test func historySurvivesReopeningTheDatabaseFile() async throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "em-hub-\(UUID().uuidString)", directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "db.sqlite")
        let first = try await repository(try LocalDatabase(url: url)).overview()
        let reopened = try await repository(try LocalDatabase(url: url)).overview()
        #expect(first == reopened)
    }

}

struct CostTrendRepositoryTests {
    private func trend(_ database: LocalDatabase? = nil, now: Date = december17) async throws -> CostTrend {
        try #require(try await repository(try database ?? LocalDatabase(), now: now).overview().trend)
    }

    @Test func showsSixMonthsOldestFirstEndingWithThisOne() async throws {
        let trend = try await trend()
        #expect(trend.months.count == 6)
        let starts = trend.months.map(\.month)
        #expect(starts == starts.sorted())
        #expect(Calendar.current.component(.month, from: trend.months.first!.month) == 7)
        #expect(Calendar.current.component(.month, from: trend.current!.month) == 12)
    }

    @Test func onlyThisMonthIsPartialAndCoversTheDaysSoFar() async throws {
        let trend = try await trend()
        #expect(trend.months.dropLast().allSatisfy { !$0.isPartial })
        #expect(trend.current?.isPartial == true)
        #expect(trend.current?.days == 16)
        #expect(trend.months.dropLast().map(\.days) == [31, 31, 30, 31, 30])
    }

    @Test func thisMonthsTotalMatchesTheDailyChart() async throws {
        let overview = try await repository(try LocalDatabase()).overview()
        #expect(overview.trend?.current?.total == overview.series.monthToDate)
    }

    @Test func earlierMonthsCostLessSoThereIsATrend() async throws {
        let full = try await trend().months.dropLast()
        // Each month back costs 3% less a day, though months differ in length.
        #expect(full.first!.total.amount < full.last!.total.amount)
        #expect(Set(full.map(\.total.amount)).count == full.count)
    }

    @Test func comparesTheMonthSoFarWithTheSameDaysLastMonth() async throws {
        let database = try LocalDatabase()
        let trend = try await trend(database)
        let november = try await MeasurementStore(database: database).series(
            metric: "cost.daily", scope: "total", from: "2026-11-01", through: "2026-11-16"
        )
        #expect(november.count == 16)
        let expected = november.reduce(Decimal(0)) { $0 + (Decimal(string: String(format: "%.2f", $1.value)) ?? 0) }
        #expect(trend.sameDaysLastMonth?.amount == expected)
        // The spike makes this month dearer, but by less than the whole month's difference.
        #expect((trend.change ?? 0) > 0.03)
    }

    @Test func backfilledMonthsAreKeptAsMeasurementsAndNotRewrittenOnTheNextLoad() async throws {
        let database = try LocalDatabase()
        _ = try await trend(database)
        let store = MeasurementStore(database: database)
        let before = try await store.series(metric: "cost.daily", scope: "total", from: "2026-07-01", through: "2026-07-31")
        #expect(before.count == 31)
        _ = try await trend(database, now: day(18))
        #expect(try await store.series(metric: "cost.daily", scope: "total", from: "2026-07-01", through: "2026-07-31") == before)
    }

    @Test func aMonthAlreadyHavingFiguresIsNotBackfilledOver() async throws {
        let database = try LocalDatabase()
        try await MeasurementStore(database: database).record([
            MeasurementPoint(metric: "cost.daily", scope: "total", period: "2026-11-05", value: 5, asOf: december17),
        ])
        let november = try await trend(database).months.first { Calendar.current.component(.month, from: $0.month) == 11 }
        #expect(november?.days == 1)
        #expect(november?.total.amount == 5)
    }

    @Test func servicesAreNotBackfilled() async throws {
        let database = try LocalDatabase()
        _ = try await trend(database)
        let november = try await MeasurementStore(database: database).series(
            metric: "cost.daily", scope: "service:ledger-service", from: "2026-11-01", through: "2026-11-30"
        )
        #expect(november.isEmpty)
    }

    @Test func aChangedFigureMovesTheTrend() async throws {
        let database = try LocalDatabase()
        let before = try await trend(database).months.last!.total.amount
        try await MeasurementStore(database: database).record([
            MeasurementPoint(metric: "cost.daily", scope: "total", period: "2026-12-16", value: 0, asOf: december17),
        ])
        let after = try await trend(database).months.last!.total.amount
        #expect(after == before - 1940)
    }
}

struct CostTrendTests {
    private func month(_ m: Int, _ total: Decimal, days: Int = 30, partial: Bool = false) -> MonthCost {
        MonthCost(month: day(1, month: m), total: Money(total), days: days, isPartial: partial)
    }

    @Test func changeIsHowFarTheMonthSoFarIsAboveTheSameDaysLastMonth() {
        let trend = CostTrend(months: [month(11, 1000), month(12, 1030, days: 10, partial: true)], sameDaysLastMonth: Money(1000))
        #expect(abs((trend.change ?? 0) - 0.03) < 0.0001)
        #expect(trend.tone == .neutral)
    }

    @Test func tenPercentMoreNeedsAttention() {
        let trend = CostTrend(months: [month(11, 1000), month(12, 1100, partial: true)], sameDaysLastMonth: Money(1000))
        #expect(trend.tone == .warn)
        let under = CostTrend(months: [month(11, 1000), month(12, 1099, partial: true)], sameDaysLastMonth: Money(1000))
        #expect(under.tone == .neutral)
    }

    @Test func lessThanLastMonthIsNegativeAndNeutral() {
        let trend = CostTrend(months: [month(11, 1000), month(12, 800, partial: true)], sameDaysLastMonth: Money(1000))
        #expect(abs((trend.change ?? 0) + 0.2) < 0.0001)
        #expect(trend.tone == .neutral)
    }

    @Test func noComparisonWhenThereIsNothingToCompareWith() {
        #expect(CostTrend(months: [month(12, 1, partial: true)], sameDaysLastMonth: nil).change == nil)
        #expect(CostTrend(months: [month(12, 1, partial: true)], sameDaysLastMonth: Money(0)).change == nil)
        #expect(CostTrend(months: [], sameDaysLastMonth: Money(5)).change == nil)
        #expect(CostTrend(months: [], sameDaysLastMonth: nil).current == nil)
    }
}
