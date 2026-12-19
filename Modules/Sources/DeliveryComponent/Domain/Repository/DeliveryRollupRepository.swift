import Foundation

/// Where the cross-team delivery figures come from.
protocol DeliveryRollupRepository: Sendable {
    func rollup() async throws(DeliveryRepositoryError) -> DeliveryRollup
}
