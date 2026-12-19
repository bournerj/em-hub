import Foundation

/// Loads engineering across every team, for the Head of Engineering.
public protocol LoadEngineeringRollup: Sendable {
    func callAsFunction() async throws(EngineeringError) -> EngineeringRollup
}

struct LoadEngineeringRollupUseCase: LoadEngineeringRollup {
    let repository: any EngineeringRollupRepository

    func callAsFunction() async throws(EngineeringError) -> EngineeringRollup {
        do { return try await repository.rollup() } catch { throw .unavailable }
    }
}
