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
    LocalServiceRepository(database: database, team: nil, delay: .zero, now: { now })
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
        #expect(overview.metrics.filter { !fromHistory.contains($0.kind) } == sample.metrics.filter { !fromHistory.contains($0.kind) })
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

private func teamRepository(_ database: LocalDatabase, _ team: String) -> LocalServiceRepository {
    LocalServiceRepository(database: database, team: team, delay: .zero, now: { december17 })
}

private func rollupRepository(_ database: LocalDatabase) -> LocalServiceRollupRepository {
    LocalServiceRollupRepository(database: database, delay: .zero, now: { december17 })
}

private let allTeams = ["Data", "Identity", "Mobile", "Payments"]

struct TeamUptimeTests {
    @Test func eachTeamHasItsOwnSeries() async throws {
        let database = try LocalDatabase()
        _ = try await teamRepository(database, "Payments").overview()
        _ = try await teamRepository(database, "Mobile").overview()
        let scopes = try await MeasurementStore(database: database).scopes(metric: "downtime.minutes")
        #expect(scopes == ["team:Mobile", "team:Payments"])
    }

    @Test func theIncidentCountsAgainstPaymentsOnly() async throws {
        let database = try LocalDatabase()
        for team in allTeams {
            let history = try #require(try await teamRepository(database, team).overview().uptimeHistory)
            // 3 December is the sixteenth day after 17 November.
            #expect((history.downtimeMinutes[16] == SampleServiceData.incidentWebDowntime) == (team == "Payments"))
        }
    }

    @Test func aTeamSeesOnlyItsOwnFigures() async throws {
        let database = try LocalDatabase()
        _ = try await teamRepository(database, "Mobile").overview()
        try await MeasurementStore(database: database).record([
            MeasurementPoint(metric: "downtime.minutes", scope: "team:Data", period: "2026-12-16", value: 500, asOf: december17),
        ])
        let mobile = try #require(try await teamRepository(database, "Mobile").overview().uptimeHistory)
        #expect(!mobile.downtimeMinutes.contains(500))
    }
}

struct UptimeRollupTests {
    @Test func eachTeamsUptimeIsWhatItsOwnScreenShows() async throws {
        let database = try LocalDatabase()
        let rollup = try await rollupRepository(database).rollup()
        #expect(rollup.teams.map(\.team) == allTeams)
        for team in rollup.teams {
            let own = try #require(try await teamRepository(database, team.team).overview().uptimeHistory)
            #expect(team.uptime == own.uptime)
        }
    }

    @Test func theHeadlineIsTheAverageOfTheTeams() async throws {
        let rollup = try await rollupRepository(try LocalDatabase()).rollup()
        let average = rollup.teams.map(\.uptime).reduce(0, +) / 4
        let figure = try #require(rollup.figures.first { $0.kind == .webUptime })
        #expect(figure.measure == .percent(average, decimals: 2))
        #expect(figure.tone == (average >= 0.999 ? .good : .warn))
    }

    @Test func aTeamMissingTheTargetIsMarkedAndPullsTheHeadlineDown() async throws {
        let database = try LocalDatabase()
        _ = try await rollupRepository(database).rollup()
        try await MeasurementStore(database: database).record([
            MeasurementPoint(metric: "downtime.minutes", scope: "team:Data", period: "2026-12-16", value: 600, asOf: december17),
        ])
        let rollup = try await rollupRepository(database).rollup()
        #expect(rollup.teams.first { $0.team == "Data" }?.uptimeTone == .warn)
        #expect(rollup.teams.first { $0.team == "Mobile" }?.uptimeTone == .neutral)
        #expect(rollup.figures.first { $0.kind == .webUptime }?.tone == .warn)
    }

    @Test func theOtherFiguresAreStillTheMadeUpData() async throws {
        let rollup = try await rollupRepository(try LocalDatabase()).rollup()
        let sample = SampleServiceRollupData.rollup(now: december17)
        #expect(rollup.figures.filter { $0.kind != .webUptime } == sample.figures.filter { $0.kind != .webUptime })
        #expect(rollup.teams.map(\.withinSla) == sample.teams.map(\.withinSla))
        #expect(rollup.teams.map(\.outOfHoursPages) == sample.teams.map(\.outOfHoursPages))
    }

    @Test func aTeamWithNoHistoryKeepsItsFigure() {
        let sample = SampleServiceRollupData.rollup(now: december17)
        let updated = sample.withUptime(["Data": history([720])])
        #expect(updated.teams.first?.uptime == 0.5)
        #expect(updated.teams.first?.errorBudgetLeft == 0)
        #expect(updated.teams.last == sample.teams.last)
    }

    @Test func reportsUnavailableWhenTheTableCannotBeSetUp() async throws {
        let database = try LocalDatabase()
        try await database.execute("CREATE TABLE measurements (x TEXT)")
        await #expect(throws: ServiceRepositoryError.unavailable) { try await rollupRepository(database).rollup() }
    }
}

private let fromHistory: Set<ServiceMetricKind> = [.webUptime, .errorBudgetLeft]

private func history(_ minutes: [Int]) -> UptimeHistory { UptimeHistory(firstDay: december17, downtimeMinutes: minutes) }

/// A month of 30 days with all the downtime on the last.
private func month(downtime: Int) -> UptimeHistory { history(Array(repeating: 0, count: 29) + [downtime]) }

struct ErrorBudgetTests {
    @Test func noDowntimeLeavesTheWholeBudget() {
        #expect(month(downtime: 0).errorBudgetLeft == 1)
        #expect(history([]).errorBudgetLeft == 1)
    }

    @Test func itIsTheShareOfTheAllowedDowntimeNotYetUsed() {
        // 99.9% of 30 days allows 43.2 minutes.
        #expect(abs(month(downtime: 24).errorBudgetLeft - (1 - 24 / 43.2)) < 0.000001)
    }

    @Test func overspendingStopsAtNothingLeft() {
        #expect(month(downtime: 44).errorBudgetLeft == 0)
        #expect(month(downtime: 600).errorBudgetLeft == 0)
    }

    @Test func thereIsBudgetLeftExactlyWhenTheTargetIsMet() {
        for minutes in 0...90 {
            let history = month(downtime: minutes)
            #expect((history.errorBudgetLeft > 0) == history.meets(target: UptimeHistory.webTarget))
        }
    }

    @Test func eachTeamsBudgetOnTheRollupIsTheOneOnItsOwnScreen() async throws {
        let database = try LocalDatabase()
        let rollup = try await rollupRepository(database).rollup()
        for team in rollup.teams {
            let overview = try await teamRepository(database, team.team).overview()
            let metric = try #require(overview.metrics.first { $0.kind == .errorBudgetLeft })
            #expect(metric.measure == .percent(team.errorBudgetLeft, decimals: 0))
            #expect(metric.tone == team.budgetTone)
            #expect(metric.note == .target(.percent(0.999, decimals: 1)))
        }
    }

    @Test func spendingMostOfTheBudgetNeedsAttention() async throws {
        let database = try LocalDatabase()
        _ = try await teamRepository(database, "Mobile").overview()
        try await MeasurementStore(database: database).record([
            MeasurementPoint(metric: "downtime.minutes", scope: "team:Mobile", period: "2026-12-16", value: 35, asOf: december17),
        ])
        let metric = try await teamRepository(database, "Mobile").overview().metrics.first { $0.kind == .errorBudgetLeft }
        #expect(metric?.tone == .warn)
    }

    @Test func aDayWithNoFigureCountsAsNoDowntime() async throws {
        let database = try LocalDatabase()
        let store = UptimeStore(database: database)
        try await store.ingest(team: nil, now: december17)
        let before = try await store.history(team: nil, now: december17)
        let worst = try #require(before.worstDay)
        try await database.execute("DELETE FROM measurements WHERE period = ?", [.text(MeasurementPeriod.day(worst.day))])
        let after = try await store.history(team: nil, now: december17)
        #expect(after.downtimeMinutes.count == before.downtimeMinutes.count)
        #expect(after.totalDowntimeMinutes == before.totalDowntimeMinutes - worst.minutes)
    }
}
