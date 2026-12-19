import Foundation

/// Made-up cross-team data. It waits `delay` before each load.
struct SampleFinanceRollupRepository: FinanceRollupRepository {
    let delay: Duration
    let now: @Sendable () -> Date

    func rollup() async throws(FinanceRepositoryError) -> FinanceRollup {
        try? await Task.sleep(for: delay)
        return SampleFinanceRollupData.rollup(now: now())
    }
}
