import Foundation
import LocalStore
import Testing

@testable import ServiceComponent

/// 17 December 2026, midday. The window is the 30 days to the 16th: 17 November to 16 December.
private let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

private func day(_ day: Int, month: Int = 12, year: Int = 2026) -> Date {
    Calendar.current.date(from: DateComponents(year: year, month: month, day: day))!
}

private func repository(_ database: LocalDatabase, now: Date = december17) -> LocalServiceRepository {
    LocalServiceRepository(database: database, delay: .zero, now: { now })
}

struct UptimeHistoryTests {
    @Test func uptimeIsTheShareOfTheWholePeriodTheSiteWasUp() {
        let history = UptimeHistory(firstDay: .now, downtimeMinutes: [0, 144, 0, 0, 0, 0, 0, 0, 0, 0])
        // 144 minutes of 10 days (14,400 minutes) is 1%.
        #expect(abs(history.uptime - 0.99) < 0.000001)
        #expect(history.totalDowntimeMinutes == 144)
        #expect(history.daysWithDowntime == 1)
    }

    @Test func noDowntimeIsFullUptimeAndNoHistoryIsToo() {
        #expect(UptimeHistory(firstDay: .now, downtimeMinutes: [0, 0, 0]).uptime == 1)
        #expect(UptimeHistory(firstDay: .now, downtimeMinutes: []).uptime == 1)
        #expect(UptimeHistory(firstDay: .now, downtimeMinutes: [0, 0, 0]).worstDay == nil)
    }

    @Test func theWorstDayIsTheOneWithMostDowntimeAndTheEarliestWinsATie() {
        let first = day(1)
        let history = UptimeHistory(firstDay: first, downtimeMinutes: [1, 5, 2, 5])
        #expect(history.worstDay?.minutes == 5)
        #expect(history.worstDay?.day == day(2))
    }

    @Test func lastDayIsTheLastEntry() {
        #expect(UptimeHistory(firstDay: day(1), downtimeMinutes: [0, 0, 0, 0]).lastDay == day(4))
    }

    @Test func meetingATargetIncludesExactlyTheTarget() {
        // 43.2 minutes down in 30 days is exactly 99.9%.
        let exact = UptimeHistory(firstDay: .now, downtimeMinutes: [Int](repeating: 0, count: 30))
        #expect(exact.meets(target: 0.999))
        let missed = UptimeHistory(firstDay: .now, downtimeMinutes: [44] + [Int](repeating: 0, count: 29))
        #expect(!missed.meets(target: 0.999))
        let met = UptimeHistory(firstDay: .now, downtimeMinutes: [43] + [Int](repeating: 0, count: 29))
        #expect(met.meets(target: 0.999))
    }
}

struct LocalServiceRepositoryTests {
    @Test func theOverviewCarriesThirtyDaysEndingYesterday() async throws {
        let history = try #require(try await repository(try LocalDatabase()).overview().uptimeHistory)
        #expect(history.downtimeMinutes.count == 30)
        #expect(history.firstDay == day(17, month: 11))
        #expect(history.lastDay == day(16))
    }

    @Test func eachDayIsKeptAsAMeasurementForTheWebsite() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        let points = try await MeasurementStore(database: database).series(metric: "downtime.minutes", scope: "web")
        #expect(points.count == 30)
        #expect(points.first?.period == "2026-11-17")
        #expect(points.last?.period == "2026-12-16")
    }

    @Test func theIncidentDayShowsItsDowntime() async throws {
        let history = try #require(try await repository(try LocalDatabase()).overview().uptimeHistory)
        #expect(history.worstDay?.day == day(3))
        #expect(history.worstDay?.minutes == SampleServiceData.incidentWebDowntime)
    }

    @Test func theHeadlineUptimeIsWorkedOutFromTheSameDays() async throws {
        let overview = try await repository(try LocalDatabase()).overview()
        let history = try #require(overview.uptimeHistory)
        let metric = try #require(overview.metrics.first { $0.kind == .webUptime })
        #expect(metric.measure == .percent(history.uptime, decimals: 2))
        #expect(metric.note == .target(.percent(0.999, decimals: 1)))
        #expect(metric.tone == .good)
    }

    @Test func missingTheTargetNeedsAttention() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        try await MeasurementStore(database: database).record([
            MeasurementPoint(metric: "downtime.minutes", scope: "web", period: "2026-12-16", value: 120, asOf: december17),
        ])
        let overview = try await repository(database).overview()
        let metric = try #require(overview.metrics.first { $0.kind == .webUptime })
        #expect(metric.tone == .warn)
        #expect(overview.uptimeHistory?.downtimeMinutes.last == 120)
    }

    @Test func everythingElseIsStillTheMadeUpData() async throws {
        let overview = try await repository(try LocalDatabase()).overview()
        let sample = SampleServiceData.overview(now: december17)
        #expect(overview.tickets == sample.tickets)
        #expect(overview.incidents == sample.incidents)
        #expect(overview.onCall == sample.onCall)
        #expect(overview.metrics.filter { $0.kind != .webUptime } == sample.metrics.filter { $0.kind != .webUptime })
    }

    @Test func loadingAgainTheSameDayChangesNothing() async throws {
        let database = try LocalDatabase()
        let repository = repository(database)
        let first = try await repository.overview()
        let second = try await repository.overview()
        #expect(first == second)
        #expect(try await MeasurementStore(database: database).series(metric: "downtime.minutes", scope: "web").count == 30)
    }

    @Test func theNextDayMovesTheWindowOnAndKeepsTheOldFigures() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        let next = try #require(try await repository(database, now: day(18).addingTimeInterval(43200)).overview().uptimeHistory)
        #expect(next.firstDay == day(18, month: 11))
        #expect(next.lastDay == day(17))
        #expect(next.downtimeMinutes.count == 30)
        // The oldest day has left the window but is still kept.
        let all = try await MeasurementStore(database: database).series(metric: "downtime.minutes", scope: "web")
        #expect(all.count == 31)
    }

    @Test func daysMissedWhileTheAppWasClosedAreFilledIn() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        let later = try #require(try await repository(database, now: day(27).addingTimeInterval(43200)).overview().uptimeHistory)
        #expect(later.downtimeMinutes.count == 30)
        #expect(later.lastDay == day(26))
        let all = try await MeasurementStore(database: database).series(metric: "downtime.minutes", scope: "web")
        #expect(all.count == 40)
    }

    @Test func aFigureEditedInTheDatabaseIsNotOverwritten() async throws {
        let database = try LocalDatabase()
        _ = try await repository(database).overview()
        try await MeasurementStore(database: database).record([
            MeasurementPoint(metric: "downtime.minutes", scope: "web", period: "2026-12-10", value: 33, asOf: december17),
        ])
        let history = try #require(try await repository(database).overview().uptimeHistory)
        #expect(history.downtimeMinutes[23] == 33)
    }

    @Test func incidentsStillOpenAndAnUnknownOneIsNotFound() async throws {
        let repository = repository(try LocalDatabase())
        let incident = try await repository.incident(id: "inc-timeouts")
        #expect(incident.title == "Payment timeouts")
        await #expect(throws: ServiceRepositoryError.notFound) { try await repository.incident(id: "missing") }
    }

    @Test func reportsUnavailableWhenTheTableCannotBeSetUp() async throws {
        let database = try LocalDatabase()
        try await database.execute("CREATE TABLE measurements (x TEXT)")
        await #expect(throws: ServiceRepositoryError.unavailable) { try await repository(database).overview() }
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
