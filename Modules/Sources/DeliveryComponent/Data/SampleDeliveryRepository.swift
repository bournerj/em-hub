import Foundation

/// Made-up data standing in for Jira until it is connected. It waits `delay`
/// before each load.
struct SampleDeliveryRepository: DeliveryRepository {
    let delay: Duration
    let now: @Sendable () -> Date

    func overview() async throws(DeliveryRepositoryError) -> DeliveryOverview {
        try? await Task.sleep(for: delay)
        return SampleDeliveryData.overview(now: now())
    }
}
