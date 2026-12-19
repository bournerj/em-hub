import Foundation

/// Where the cross-team finance figures come from.
protocol FinanceRollupRepository: Sendable {
    func rollup() async throws(FinanceRepositoryError) -> FinanceRollup
}
