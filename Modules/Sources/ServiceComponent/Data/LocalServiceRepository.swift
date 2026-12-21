import Foundation
import LocalStore

/// Service data whose website downtime history is kept in the local database.
/// Each day's downtime is a measurement, so the headline uptime and the chart
/// both come from the same rows. A team's screen reads that team's own series.
///
/// Tickets, incidents and on-call are still made up. It waits `delay` before
/// each load, like a network would.
struct LocalServiceRepository: ServiceRepository {
    private let uptime: UptimeStore
    private let team: String?
    private let delay: Duration
    private let now: @Sendable () -> Date

    /// - Parameter team: Whose downtime to show; the website as a whole if nil.
    init(database: LocalDatabase, team: String?, delay: Duration, now: @escaping @Sendable () -> Date = { .now }) {
        uptime = UptimeStore(database: database)
        self.team = team
        self.delay = delay
        self.now = now
    }

    func overview() async throws(ServiceRepositoryError) -> ServiceOverview {
        try? await Task.sleep(for: delay)
        do {
            let today = now()
            try await uptime.ingest(team: team, now: today)
            return SampleServiceData.overview(now: today, uptime: try await uptime.history(team: team, now: today))
        } catch {
            throw .unavailable
        }
    }

    func incident(id: String) async throws(ServiceRepositoryError) -> IncidentDetail {
        try? await Task.sleep(for: delay)
        guard let incident = SampleServiceData.incidents(now: now()).first(where: { $0.id == id }) else { throw .notFound }
        return incident
    }
}
