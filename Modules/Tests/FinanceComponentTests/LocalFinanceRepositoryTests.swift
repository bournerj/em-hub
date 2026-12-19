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
        #expect(overview == SampleFinanceData.overview(now: december17))
    }

    @Test func eachDayIsKeptAsAMeasurement() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        let points = try await MeasurementStore(database: database).series(metric: "cost.daily", scope: "total")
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
        #expect(try await MeasurementStore(database: database).series(metric: "cost.daily", scope: "total").count == 16)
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
