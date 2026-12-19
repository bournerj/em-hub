import Foundation

enum ServiceRepositoryError: Error, Sendable {
    case notFound
    case unavailable
}

/// Where service data comes from. The domain layer owns this protocol; the data
/// layer implements it, so use cases never know whether the data is made up or
/// fetched from the support desk, monitoring and the incident tracker.
protocol ServiceRepository: Sendable {
    func overview() async throws(ServiceRepositoryError) -> ServiceOverview
    func incident(id: String) async throws(ServiceRepositoryError) -> IncidentDetail
}
