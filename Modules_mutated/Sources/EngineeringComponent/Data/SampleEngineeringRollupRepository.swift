import Foundation

/// Made-up cross-team data. It waits `delay` before each load.
struct SampleEngineeringRollupRepository: EngineeringRollupRepository {
    let delay: Duration
    let now: @Sendable () -> Date

    func rollup() async throws(EngineeringRepositoryError) -> EngineeringRollup {
        try? await Task.sleep(for: delay)
        return SampleEngineeringRollupData.rollup(now: now())
    }
}
