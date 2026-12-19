import Foundation

enum RisksRepositoryError: Error, Sendable {
    case unavailable
}

/// Where the risk and decision log comes from. It returns every team's entries;
/// the use case decides what each audience may see.
protocol RisksRepository: Sendable {
    func risks() async throws(RisksRepositoryError) -> [Risk]
    func decisions() async throws(RisksRepositoryError) -> [Decision]
}
