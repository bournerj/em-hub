import Foundation

/// Loads service across every team, for the Head of Engineering.
public protocol LoadServiceRollup: Sendable {
    func callAsFunction() async throws(ServiceError) -> ServiceRollup
}

struct LoadServiceRollupUseCase: LoadServiceRollup {
    let repository: any ServiceRollupRepository

    func callAsFunction() async throws(ServiceError) -> ServiceRollup {
        do { return try await repository.rollup() } catch { throw .unavailable }
    }
}
