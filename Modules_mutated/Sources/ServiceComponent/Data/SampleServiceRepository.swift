import Foundation

/// Made-up data standing in for the support desk, monitoring and the incident
/// tracker until they are connected. It waits `delay` before each load.
struct SampleServiceRepository: ServiceRepository {
    let delay: Duration
    let now: @Sendable () -> Date

    func overview() async throws(ServiceRepositoryError) -> ServiceOverview {
        try? await Task.sleep(for: delay)
        return SampleServiceData.overview(now: now())
    }

    func incident(id: String) async throws(ServiceRepositoryError) -> IncidentDetail {
        try? await Task.sleep(for: delay)
        guard let incident = SampleServiceData.incidents(now: now()).first(where: { $0.id == id }) else {
            throw .notFound
        }
        return incident
    }
}
