import Foundation
import LocalStore
import Testing

@testable import DeliveryComponent

/// Thursday 17 December 2026, midday. The last whole week began on Monday 7 December (week 50).
private let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
    Calendar.current.date(from: DateComponents(year: year, month: month, day: day))!
}

private func repository(_ database: LocalDatabase, now: Date = december17) -> LocalDeliveryRepository {
    LocalDeliveryRepository(database: database, delay: .zero, now: { now })
}

private func history(_ days: [Double]) -> LeadTimeHistory { LeadTimeHistory(firstWeek: date(2026, 9, 21), medianDays: days) }

struct LeadTimeHistoryTests {
    @Test func theHeadlineIsTheAverageOfTheLastFourWeeks() {
        #expect(history([9, 9, 9, 9, 1, 2, 3, 4]).recent == 2.5)
    }

    @Test func itIsComparedWithTheFourWeeksBefore() {
        let history = history([4, 4, 4, 4, 5, 5, 5, 5])
        #expect(history.earlier == 4)
        #expect(history.recent == 5)
        #expect(abs((history.change ?? 0) - 0.25) < 0.000001)
    }

    @Test func withUnderEightWeeksThereIsNothingToCompare() {
        let short = history([3, 3, 3, 3, 3, 3, 3])
        #expect(short.recent == 3)
        #expect(short.earlier == nil)
        #expect(short.change == nil)
        #expect(short.tone == .neutral)
    }

    @Test func noHistoryHasNoFigures() {
        let empty = history([])
        #expect(empty.recent == nil && empty.earlier == nil && empty.change == nil && empty.lastWeek == nil)
    }

    @Test func twentyPercentLongerNeedsAttentionAndTenPercentShorterIsGood() {
        #expect(history([4, 4, 4, 4, 4.8, 4.8, 4.8, 4.8]).tone == .warn)
        #expect(history([4, 4, 4, 4, 4.7, 4.7, 4.7, 4.7]).tone == .neutral)
        #expect(history([4, 4, 4, 4, 3.6, 3.6, 3.6, 3.6]).tone == .good)
        #expect(history([4, 4, 4, 4, 3.7, 3.7, 3.7, 3.7]).tone == .neutral)
    }

    @Test func lastWeekIsTheMondayOfTheLastEntry() {
        #expect(history([1, 1, 1]).lastWeek == date(2026, 10, 5))
    }
}

struct LocalDeliveryRepositoryTests {
    @Test func theOverviewCarriesTwelveWholeWeeksEndingLastWeek() async throws {
        let history = try #require(try await repository(try LocalDatabase()).overview().leadTime)
        #expect(history.medianDays.count == 12)
        #expect(history.firstWeek == date(2026, 9, 21))
        #expect(history.lastWeek == date(2026, 12, 7))
    }

    @Test func eachWeekIsKeptAsAMeasurement() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        let points = try await MeasurementStore(database: database).series(metric: "lead_time.median_days", scope: "all")
        #expect(points.count == 12)
        #expect(points.first?.period == "2026-W39")
        #expect(points.last?.period == "2026-W50")
        #expect(points.allSatisfy { $0.definitionVersion == 1 })
    }

    @Test func theHeadlineAndChartComeFromTheSameWeeks() async throws {
        let overview = try await repository(try LocalDatabase()).overview()
        let history = try #require(overview.leadTime)
        let metric = try #require(overview.metrics.first { $0.kind == .leadTime })
        #expect(metric.measure == .days(try #require(history.recent)))
        #expect(metric.tone == history.tone)
    }

    @Test func theNoteSaysWhichWayItMoved() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        let store = MeasurementStore(database: database)
        // Make the last four weeks much longer.
        try await store.record(["2026-W47", "2026-W48", "2026-W49", "2026-W50"].map {
            MeasurementPoint(metric: "lead_time.median_days", scope: "all", period: $0, value: 9, asOf: december17)
        })
        let longer = try await repository(database).overview().metrics.first { $0.kind == .leadTime }
        if case .leadTimeUp = longer?.note {} else { Issue.record("expected leadTimeUp, got \(String(describing: longer?.note))") }
        #expect(longer?.tone == .warn)

        try await store.record(["2026-W47", "2026-W48", "2026-W49", "2026-W50"].map {
            MeasurementPoint(metric: "lead_time.median_days", scope: "all", period: $0, value: 1, asOf: december17)
        })
        let shorter = try await repository(database).overview().metrics.first { $0.kind == .leadTime }
        if case .leadTimeDown = shorter?.note {} else { Issue.record("expected leadTimeDown, got \(String(describing: shorter?.note))") }
        #expect(shorter?.tone == .good)
    }

    @Test func aSteadyFigureSaysSteady() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        let store = MeasurementStore(database: database)
        try await store.record((39...50).map {
            MeasurementPoint(metric: "lead_time.median_days", scope: "all", period: "2026-W\($0)", value: 4, asOf: december17)
        })
        let metric = try await repository(database).overview().metrics.first { $0.kind == .leadTime }
        #expect(metric?.note == .leadTimeSteady)
        #expect(metric?.tone == .neutral)
    }

    @Test func everythingElseIsStillTheMadeUpData() async throws {
        let overview = try await repository(try LocalDatabase()).overview()
        let sample = SampleDeliveryData.overview(now: december17)
        #expect(overview.items == sample.items)
        #expect(overview.milestones == sample.milestones)
        #expect(overview.dependencies == sample.dependencies)
        #expect(overview.metrics.filter { $0.kind != .leadTime } == sample.metrics.filter { $0.kind != .leadTime })
    }

    @Test func loadingAgainTheSameWeekChangesNothing() async throws {
        let database = try LocalDatabase()
        let repository = repository(database)
        let first = try await repository.overview()
        #expect(try await repository.overview() == first)
        #expect(try await MeasurementStore(database: database).series(metric: "lead_time.median_days", scope: "all").count == 12)
    }

    @Test func nextWeekAddsOneWeekAndKeepsTheOldOnes() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        let nextWeek = Calendar.current.date(byAdding: .day, value: 7, to: december17)!
        let history = try #require(try await repository(database, now: nextWeek).overview().leadTime)
        #expect(history.medianDays.count == 12)
        #expect(history.firstWeek == date(2026, 9, 28))
        #expect(history.lastWeek == date(2026, 12, 14))
        #expect(try await MeasurementStore(database: database).series(metric: "lead_time.median_days", scope: "all").count == 13)
    }

    @Test func weeksMissedWhileTheAppWasClosedAreFilledIn() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        let later = Calendar.current.date(byAdding: .day, value: 21, to: december17)!
        let history = try #require(try await repository(database, now: later).overview().leadTime)
        #expect(history.medianDays.count == 12)
        #expect(try await MeasurementStore(database: database).series(metric: "lead_time.median_days", scope: "all").count == 15)
    }

    @Test func theNewYearContinuesTheSeriesInOrder() async throws {
        let database = try LocalDatabase()
        let january = date(2027, 1, 13)
        let history = try #require(try await repository(database, now: january).overview().leadTime)
        #expect(history.medianDays.count == 12)
        let periods = try await MeasurementStore(database: database).series(metric: "lead_time.median_days", scope: "all").map(\.period)
        #expect(periods == periods.sorted())
        #expect(periods.contains("2026-W53"))
        #expect(periods.last == "2027-W01")
    }

    @Test func aFigureEditedInTheDatabaseIsNotOverwritten() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        try await MeasurementStore(database: database).record([
            MeasurementPoint(metric: "lead_time.median_days", scope: "all", period: "2026-W45", value: 7.5, asOf: december17),
        ])
        let history = try #require(try await repository(database).overview().leadTime)
        #expect(history.medianDays[6] == 7.5)
    }

    @Test func reportsUnavailableWhenTheTableCannotBeSetUp() async throws {
        let database = try LocalDatabase()
        try await database.execute("CREATE TABLE measurements (x TEXT)")
        await #expect(throws: DeliveryRepositoryError.unavailable) { try await repository(database).overview() }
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
