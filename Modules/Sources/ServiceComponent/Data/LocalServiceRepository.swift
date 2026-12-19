import Foundation
import LocalStore

/// Service data whose website downtime history is kept in the local database.
/// Each day's downtime is a measurement, so the headline uptime and the chart
/// both come from the same rows.
///
/// There is no monitoring connected yet, so it stands in for the nightly ingest:
/// on each load it adds a made-up figure for every day of the last 30 that it
/// doesn't have yet, which also gives history on the first run. Tickets,
/// incidents and on-call are still made up. It waits `delay` before each load,
/// like a network would.
struct LocalServiceRepository: ServiceRepository {
    /// What is kept: whole minutes the website was down, per day.
    static let metric = "downtime.minutes"
    static let webScope = "web"

    private let store: MeasurementStore
    private let delay: Duration
    private let now: @Sendable () -> Date

    init(database: LocalDatabase, delay: Duration, now: @escaping @Sendable () -> Date = { .now }) {
        store = MeasurementStore(database: database)
        self.delay = delay
        self.now = now
    }

    func overview() async throws(ServiceRepositoryError) -> ServiceOverview {
        try? await Task.sleep(for: delay)
        do {
            let today = now()
            try await ingest(now: today)
            return SampleServiceData.overview(now: today, uptime: try await history(now: today))
        } catch {
            throw .unavailable
        }
    }

    func incident(id: String) async throws(ServiceRepositoryError) -> IncidentDetail {
        try? await Task.sleep(for: delay)
        guard let incident = SampleServiceData.incidents(now: now()).first(where: { $0.id == id }) else { throw .notFound }
        return incident
    }

    /// Adds the days of the window that have no figure yet.
    private func ingest(now: Date) async throws {
        let calendar = Calendar.current
        let window = SampleServiceData.uptimeWindow(now: now)
        let kept = Set(try await store.series(
            metric: Self.metric, scope: Self.webScope, from: MeasurementPeriod.day(window.first), through: MeasurementPeriod.day(window.last)
        ).map(\.period))
        let added: [MeasurementPoint] = (0..<SampleServiceData.uptimeWindowDays).compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: window.first),
                  !kept.contains(MeasurementPeriod.day(day)) else { return nil }
            return MeasurementPoint(
                metric: Self.metric, scope: Self.webScope, period: MeasurementPeriod.day(day),
                value: Double(SampleServiceData.webDowntimeMinutes(on: day, now: now)), asOf: now
            )
        }
        try await store.record(added)
    }

    /// The last 30 days of downtime, oldest first. A day with no figure counts as no downtime.
    private func history(now: Date) async throws -> UptimeHistory {
        let calendar = Calendar.current
        let window = SampleServiceData.uptimeWindow(now: now)
        let points = try await store.series(
            metric: Self.metric, scope: Self.webScope, from: MeasurementPeriod.day(window.first), through: MeasurementPeriod.day(window.last)
        )
        let byPeriod = Dictionary(points.map { ($0.period, Int($0.value)) }) { $1 }
        let minutes = (0..<SampleServiceData.uptimeWindowDays).map { offset -> Int in
            guard let day = calendar.date(byAdding: .day, value: offset, to: window.first) else { return 0 }
            return byPeriod[MeasurementPeriod.day(day)] ?? 0
        }
        return UptimeHistory(firstDay: window.first, downtimeMinutes: minutes)
    }
}
