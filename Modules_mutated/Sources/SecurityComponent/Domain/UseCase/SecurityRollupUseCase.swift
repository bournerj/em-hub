import Foundation

/// Loads security across every team, for the Head of Engineering. It holds
/// totals and team counts only.
public protocol LoadSecurityRollup: Sendable {
    func callAsFunction() async throws(SecurityError) -> SecurityRollup
}

struct LoadSecurityRollupUseCase: LoadSecurityRollup {
    let repository: any SecurityRollupRepository

    func callAsFunction() async throws(SecurityError) -> SecurityRollup {
        do { return try await repository.rollup() } catch { throw .unavailable }
    }
}
