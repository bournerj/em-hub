import Foundation

/// Loads finance across every team, for the Head of Engineering.
public protocol LoadFinanceRollup: Sendable {
    func callAsFunction() async throws(FinanceError) -> FinanceRollup
}

struct LoadFinanceRollupUseCase: LoadFinanceRollup {
    let repository: any FinanceRollupRepository

    func callAsFunction() async throws(FinanceError) -> FinanceRollup {
        do { return try await repository.rollup() } catch { throw .unavailable }
    }
}
