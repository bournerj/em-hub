import Foundation
import LocalStore

/// The cross-team service figures, with each team's web uptime and error budget
/// worked out from the same measurements the teams' own screens use. The other figures are still
/// made up. It waits `delay` before each load, like a network would.
struct LocalServiceRollupRepository: ServiceRollupRepository {
    private let uptime: UptimeStore
    private let delay: Duration
    private let now: @Sendable () -> Date

    init(database: LocalDatabase, delay: Duration, now: @escaping @Sendable () -> Date = { .now }) {
        uptime = UptimeStore(database: database)
        self.delay = delay
        self.now = now
    }

    func rollup() async throws(ServiceRepositoryError) -> ServiceRollup {
        try? await Task.sleep(for: delay)
        do {
            let today = now()
            var byTeam: [String: UptimeHistory] = [:]
            for team in SampleServiceRollupData.teams {
                try await uptime.ingest(team: team, now: today)
                byTeam[team] = try await uptime.history(team: team, now: today)
            }
            return SampleServiceRollupData.rollup(now: today).withUptime(byTeam)
        } catch {
            throw .unavailable
        }
    }
}
