import Foundation

enum EngineeringRepositoryError: Error, Sendable {
    case notFound
    case unavailable
}

/// Where engineering data comes from. The domain layer owns this protocol; the
/// data layer implements it, so use cases never know whether the data is made
/// up or fetched from GitHub and the CI system.
protocol EngineeringRepository: Sendable {
    func overview() async throws(EngineeringRepositoryError) -> EngineeringOverview
    func repository(id: String) async throws(EngineeringRepositoryError) -> RepositoryDetail
}
