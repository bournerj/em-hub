import Foundation
import LocalStore

/// Keeps and reads website downtime as measurements, one series per team (or
/// one that is no team's). Both a team's Service screen and the Head of
/// Engineering's rollup read through this, so the two can't disagree.
///
/// There is no monitoring connected yet, so `ingest` stands in for the nightly
/// job: it adds a made-up figure for every one of the last 30 days that has
/// none, which also gives history on the first run.
struct UptimeStore: Sendable {
    /// What is kept: whole minutes the website was down, per day.
    static let metric = "downtime.minutes"

    private let store: MeasurementStore

    init(database: LocalDatabase) {
        store = MeasurementStore(database: database)
    }

    /// Whose figures: a team's, or the website as a whole when there is no team.
    static func scope(team: String?) -> String { team.map { "team:\($0)" } ?? "web" }

    func ingest(team: String?, now: Date) async throws {
        let calendar = Calendar.current
        let window = SampleServiceData.uptimeWindow(now: now)
        let scope = Self.scope(team: team)
        let kept = Set(try await store.series(
            metric: Self.metric, scope: scope, from: MeasurementPeriod.day(window.first), through: MeasurementPeriod.day(window.last)
        ).map(\.period))
        let added: [MeasurementPoint] = (0..<SampleServiceData.uptimeWindowDays).compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: window.first),
                  !kept.contains(MeasurementPeriod.day(day)) else { return nil }
            return MeasurementPoint(
                metric: Self.metric, scope: scope, period: MeasurementPeriod.day(day),
                value: Double(SampleServiceData.webDowntimeMinutes(on: day, now: now, team: team)), asOf: now
            )
        }
        try await store.record(added)
    }

    /// The last 30 days of downtime, oldest first. A day with no figure counts as no downtime.
    func history(team: String?, now: Date) async throws -> UptimeHistory {
        let calendar = Calendar.current
        let window = SampleServiceData.uptimeWindow(now: now)
        let points = try await store.series(
            metric: Self.metric, scope: Self.scope(team: team),
            from: MeasurementPeriod.day(window.first), through: MeasurementPeriod.day(window.last)
        )
        let byPeriod = Dictionary(points.map { ($0.period, Int($0.value)) }) { $1 }
        let minutes = (0..<SampleServiceData.uptimeWindowDays).map { offset -> Int in
            guard let day = calendar.date(byAdding: .day, value: offset, to: window.first) else { return 0 }
            return byPeriod[MeasurementPeriod.day(day)] ?? 0
        }
        return UptimeHistory(firstDay: window.first, downtimeMinutes: minutes)
    }
}
