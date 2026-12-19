import Foundation

/// Made-up data standing in for GitHub and the CI system until they are
/// connected. It waits `delay` before each load, like a network would.
struct SampleEngineeringRepository: EngineeringRepository {
    let delay: Duration
    let now: @Sendable () -> Date

    func overview() async throws(EngineeringRepositoryError) -> EngineeringOverview {
        try? await Task.sleep(for: delay)
        return SampleEngineeringData.overview(now: now())
    }

    func repository(id: String) async throws(EngineeringRepositoryError) -> RepositoryDetail {
        try? await Task.sleep(for: delay)
        guard let detail = SampleEngineeringData.repositories(now: now()).first(where: { $0.id == id }) else {
            throw .notFound
        }
        return detail
    }
}
