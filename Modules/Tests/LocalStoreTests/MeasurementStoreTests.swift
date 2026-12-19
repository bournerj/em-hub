import Foundation
import Testing

@testable import LocalStore

private let noon = Date(timeIntervalSince1970: 1_800_000_000)

private func store() throws -> MeasurementStore { MeasurementStore(database: try LocalDatabase()) }

private func cost(_ period: String, _ value: Double, scope: String = "total", version: Int = 1, asOf: Date = noon) -> MeasurementPoint {
    MeasurementPoint(metric: "cost.daily", scope: scope, period: period, value: value, definitionVersion: version, asOf: asOf)
}

struct MeasurementStoreTests {
    @Test func aRecordedFigureComesBack() async throws {
        let store = try store()
        try await store.record([cost("2026-12-01", 12.5, scope: "service:a", version: 2)])
        let series = try await store.series(metric: "cost.daily", scope: "service:a")
        #expect(series == [cost("2026-12-01", 12.5, scope: "service:a", version: 2)])
    }

    @Test func aSeriesIsOldestFirstWhateverTheOrderRecorded() async throws {
        let store = try store()
        try await store.record([cost("2026-12-03", 3), cost("2026-12-01", 1), cost("2026-12-02", 2)])
        #expect(try await store.series(metric: "cost.daily", scope: "total").map(\.value) == [1, 2, 3])
    }

    @Test func recordingTheSameKeyAgainReplacesTheFigure() async throws {
        let store = try store()
        try await store.record([cost("2026-12-01", 1, version: 1)])
        try await store.record([cost("2026-12-01", 9, version: 2, asOf: noon + 60)])
        let series = try await store.series(metric: "cost.daily", scope: "total")
        #expect(series.count == 1)
        #expect(series.first?.value == 9)
        #expect(series.first?.definitionVersion == 2)
        #expect(series.first?.asOf == noon + 60)
    }

    @Test func aRangeIncludesBothEnds() async throws {
        let store = try store()
        try await store.record((1...5).map { cost("2026-12-0\($0)", Double($0)) })
        let range = try await store.series(metric: "cost.daily", scope: "total", from: "2026-12-02", through: "2026-12-04")
        #expect(range.map(\.value) == [2, 3, 4])
        #expect(try await store.series(metric: "cost.daily", scope: "total", from: "2026-12-04").map(\.value) == [4, 5])
        #expect(try await store.series(metric: "cost.daily", scope: "total", through: "2026-12-02").map(\.value) == [1, 2])
    }

    @Test func metricsAndScopesAreKeptApart() async throws {
        let store = try store()
        try await store.record([
            cost("2026-12-01", 1, scope: "total"), cost("2026-12-01", 2, scope: "service:a"),
            MeasurementPoint(metric: "uptime", scope: "total", period: "2026-12-01", value: 0.99, asOf: noon),
        ])
        #expect(try await store.series(metric: "cost.daily", scope: "total").map(\.value) == [1])
        #expect(try await store.series(metric: "cost.daily", scope: "service:a").map(\.value) == [2])
        #expect(try await store.series(metric: "uptime", scope: "total").map(\.value) == [0.99])
        #expect(try await store.series(metric: "cost.daily", scope: "nobody").isEmpty)
    }

    @Test func latestIsTheNewestPeriod() async throws {
        let store = try store()
        #expect(try await store.latest(metric: "cost.daily", scope: "total") == nil)
        try await store.record([cost("2026-12-02", 2), cost("2026-12-09", 9), cost("2026-12-05", 5)])
        #expect(try await store.latest(metric: "cost.daily", scope: "total")?.value == 9)
    }

    @Test func scopesAreListedInNameOrderWithoutRepeats() async throws {
        let store = try store()
        try await store.record([cost("2026-12-01", 1, scope: "service:b"), cost("2026-12-01", 1, scope: "service:a"), cost("2026-12-02", 1, scope: "service:a")])
        #expect(try await store.scopes(metric: "cost.daily") == ["service:a", "service:b"])
        #expect(try await store.scopes(metric: "uptime").isEmpty)
    }

    @Test func recordingNothingIsFine() async throws {
        let store = try store()
        try await store.record([])
        #expect(try await store.series(metric: "cost.daily", scope: "total").isEmpty)
    }

    @Test func figuresSurviveReopeningTheDatabaseFile() async throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "em-hub-\(UUID().uuidString)", directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "db.sqlite")
        try await MeasurementStore(database: try LocalDatabase(url: url)).record([cost("2026-12-01", 42)])
        let reopened = try await MeasurementStore(database: try LocalDatabase(url: url)).series(metric: "cost.daily", scope: "total")
        #expect(reopened.map(\.value) == [42])
    }

    @Test func manyStoresOverOneDatabaseShareTheSameFigures() async throws {
        let database = try LocalDatabase()
        try await MeasurementStore(database: database).record([cost("2026-12-01", 7)])
        #expect(try await MeasurementStore(database: database).latest(metric: "cost.daily", scope: "total")?.value == 7)
    }
}

struct MeasurementPeriodTests {
    private let calendar = Calendar(identifier: .gregorian)

    @Test func aDayIsWrittenSoItSortsByDate() {
        let date = calendar.date(from: DateComponents(year: 2026, month: 3, day: 9, hour: 15))!
        #expect(MeasurementPeriod.day(date, calendar: calendar) == "2026-03-09")
        #expect(MeasurementPeriod.day(date, calendar: calendar) < "2026-12-01")
    }

    @Test func aDayReadsBackAsTheStartOfThatDay() {
        let date = MeasurementPeriod.date(ofDay: "2026-03-09", calendar: calendar)
        #expect(date == calendar.date(from: DateComponents(year: 2026, month: 3, day: 9)))
    }

    @Test func textThatIsNotADayIsNil() {
        #expect(MeasurementPeriod.date(ofDay: "2026-W50", calendar: calendar) == nil)
        #expect(MeasurementPeriod.date(ofDay: "2026-3-9", calendar: calendar) == nil)
        #expect(MeasurementPeriod.date(ofDay: "", calendar: calendar) == nil)
    }
}

struct MeasurementWeekTests {
    private let calendar = Calendar(identifier: .gregorian)

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 15))!
    }

    @Test func aWeekIsNamedByItsIsoNumber() {
        #expect(MeasurementPeriod.week(date(2026, 12, 17), calendar: calendar) == "2026-W51")
        #expect(MeasurementPeriod.week(date(2026, 1, 1), calendar: calendar) == "2026-W01")
    }

    @Test func weeksStartOnMonday() {
        #expect(MeasurementPeriod.week(date(2026, 12, 13), calendar: calendar) == "2026-W50")  // Sunday
        #expect(MeasurementPeriod.week(date(2026, 12, 14), calendar: calendar) == "2026-W51")  // Monday
    }

    @Test func theLastDaysOfDecemberCanBelongToTheNextYearsFirstWeek() {
        #expect(MeasurementPeriod.week(date(2025, 12, 29), calendar: calendar) == "2026-W01")
        #expect(MeasurementPeriod.week(date(2027, 1, 1), calendar: calendar) == "2026-W53")
    }

    @Test func weeksSortInDateOrderAcrossNewYear() {
        let weeks = [date(2027, 1, 12), date(2026, 12, 20), date(2026, 3, 2)].map { MeasurementPeriod.week($0, calendar: calendar) }
        #expect(weeks.sorted() == ["2026-W10", "2026-W51", "2027-W02"])
    }

    @Test func aWeekReadsBackAsItsMonday() {
        let monday = MeasurementPeriod.date(ofWeek: "2026-W51", calendar: calendar)
        #expect(monday == calendar.date(from: DateComponents(year: 2026, month: 12, day: 14)))
        #expect(MeasurementPeriod.date(ofWeek: "2026-W01", calendar: calendar) == calendar.date(from: DateComponents(year: 2025, month: 12, day: 29)))
    }

    @Test func textThatIsNotAWeekIsNil() {
        #expect(MeasurementPeriod.date(ofWeek: "2026-12-17", calendar: calendar) == nil)
        #expect(MeasurementPeriod.date(ofWeek: "2026-W5", calendar: calendar) == nil)
        #expect(MeasurementPeriod.date(ofWeek: "", calendar: calendar) == nil)
    }
}
