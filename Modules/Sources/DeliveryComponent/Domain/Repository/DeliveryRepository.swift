import Foundation

enum DeliveryRepositoryError: Error, Sendable {
    case unavailable
}

/// Where delivery data comes from. The domain layer owns this protocol; the
/// data layer implements it, so use cases never know whether the data is made
/// up or fetched from Jira.
protocol DeliveryRepository: Sendable {
    func overview() async throws(DeliveryRepositoryError) -> DeliveryOverview
}
