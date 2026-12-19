import Foundation

/// Made-up cross-team data. It waits `delay` before each load.
struct SamplePeopleRollupRepository: PeopleRollupRepository {
    let delay: Duration
    let now: @Sendable () -> Date

    func rollup() async throws(PeopleRepositoryError) -> PeopleRollup {
        try? await Task.sleep(for: delay)
        return SamplePeopleRollupData.rollup(now: now())
    }
}
