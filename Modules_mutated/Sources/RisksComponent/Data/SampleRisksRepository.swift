import Foundation

/// Made-up data standing in for the team's risk and decision log until it is
/// connected. It waits `delay` before each load.
struct SampleRisksRepository: RisksRepository {
    let delay: Duration
    let now: @Sendable () -> Date

    func risks() async throws(RisksRepositoryError) -> [Risk] {
        try? await Task.sleep(for: delay)
        return SampleRisksData.risks(now: now())
    }

    func decisions() async throws(RisksRepositoryError) -> [Decision] {
        SampleRisksData.decisions(now: now())
    }
}
