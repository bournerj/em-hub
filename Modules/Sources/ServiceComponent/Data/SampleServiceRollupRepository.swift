import Foundation

/// Made-up cross-team data. It waits `delay` before each load.
struct SampleServiceRollupRepository: ServiceRollupRepository {
    let delay: Duration
    let now: @Sendable () -> Date

    func rollup() async throws(ServiceRepositoryError) -> ServiceRollup {
        try? await Task.sleep(for: delay)
        return SampleServiceRollupData.rollup(now: now())
    }
}
