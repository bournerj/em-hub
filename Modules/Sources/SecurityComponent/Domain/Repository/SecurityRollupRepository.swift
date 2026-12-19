import Foundation

/// Where the cross-team security figures come from.
protocol SecurityRollupRepository: Sendable {
    func rollup() async throws(SecurityRepositoryError) -> SecurityRollup
}
