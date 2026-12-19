import Foundation

/// Loads the Delivery screen's data.
public protocol LoadDelivery: Sendable {
    func callAsFunction() async throws(DeliveryError) -> DeliveryOverview
}

struct LoadDeliveryUseCase: LoadDelivery {
    let repository: any DeliveryRepository

    func callAsFunction() async throws(DeliveryError) -> DeliveryOverview {
        do { return try await repository.overview() } catch { throw .unavailable }
    }
}
