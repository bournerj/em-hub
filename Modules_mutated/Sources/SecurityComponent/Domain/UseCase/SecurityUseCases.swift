import Foundation

/// Loads the Security screen's data.
public protocol LoadSecurity: Sendable {
    func callAsFunction() async throws(SecurityError) -> SecurityOverview
}

struct LoadSecurityUseCase: LoadSecurity {
    let repository: any SecurityRepository

    func callAsFunction() async throws(SecurityError) -> SecurityOverview {
        do { return try await repository.overview() } catch { throw .unavailable }
    }
}
