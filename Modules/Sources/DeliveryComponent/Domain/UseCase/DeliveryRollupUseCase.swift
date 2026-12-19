import Foundation

/// Loads delivery across every team, for the Head of Engineering.
public protocol LoadDeliveryRollup: Sendable {
    func callAsFunction() async throws(DeliveryError) -> DeliveryRollup
}

struct LoadDeliveryRollupUseCase: LoadDeliveryRollup {
    let repository: any DeliveryRollupRepository

    func callAsFunction() async throws(DeliveryError) -> DeliveryRollup {
        do { return try await repository.rollup() } catch { throw .unavailable }
    }
}
