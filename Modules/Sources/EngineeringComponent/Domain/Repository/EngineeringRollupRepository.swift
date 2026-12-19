import Foundation

/// Where the cross-team engineering figures come from.
protocol EngineeringRollupRepository: Sendable {
    func rollup() async throws(EngineeringRepositoryError) -> EngineeringRollup
}
