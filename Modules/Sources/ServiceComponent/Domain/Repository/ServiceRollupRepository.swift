import Foundation

/// Where the cross-team service figures come from.
protocol ServiceRollupRepository: Sendable {
    func rollup() async throws(ServiceRepositoryError) -> ServiceRollup
}
