import Foundation

/// Made-up data standing in for the scanners, the certificate inventory and
/// the audit calendar until they are connected. It waits `delay` before each load.
struct SampleSecurityRepository: SecurityRepository {
    let delay: Duration
    let now: @Sendable () -> Date

    func overview() async throws(SecurityRepositoryError) -> SecurityOverview {
        try? await Task.sleep(for: delay)
        return SampleSecurityData.overview(now: now())
    }
}
