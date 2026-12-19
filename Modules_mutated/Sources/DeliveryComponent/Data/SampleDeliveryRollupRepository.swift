import Foundation

/// Made-up cross-team data. It waits `delay` before each load.
struct SampleDeliveryRollupRepository: DeliveryRollupRepository {
    let delay: Duration
    let now: @Sendable () -> Date

    func rollup() async throws(DeliveryRepositoryError) -> DeliveryRollup {
        try? await Task.sleep(for: delay)
        return SampleDeliveryRollupData.rollup(now: now())
    }
}
