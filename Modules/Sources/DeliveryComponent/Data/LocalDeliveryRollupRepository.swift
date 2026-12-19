import Foundation
import LocalStore

/// The cross-team delivery figures, with each team's lead time read from the
/// same measurements the teams' own screens use. The roadmap and dependencies
/// are still made up. It waits `delay` before each load, like a network would.
struct LocalDeliveryRollupRepository: DeliveryRollupRepository {
    private let leadTime: LeadTimeStore
    private let delay: Duration
    private let now: @Sendable () -> Date

    init(database: LocalDatabase, delay: Duration, now: @escaping @Sendable () -> Date = { .now }) {
        leadTime = LeadTimeStore(database: database)
        self.delay = delay
        self.now = now
    }

    func rollup() async throws(DeliveryRepositoryError) -> DeliveryRollup {
        try? await Task.sleep(for: delay)
        do {
            let today = now()
            var leadTimes: [TeamLeadTime] = []
            for team in SampleDeliveryRollupData.teams {
                try await leadTime.ingest(team: team, now: today)
                leadTimes.append(TeamLeadTime(team: team, history: try await leadTime.history(team: team, now: today)))
            }
            return SampleDeliveryRollupData.rollup(now: today).withLeadTimes(leadTimes)
        } catch {
            throw .unavailable
        }
    }
}
