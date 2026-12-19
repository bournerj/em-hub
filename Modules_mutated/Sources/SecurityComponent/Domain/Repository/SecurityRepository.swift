import Foundation

enum SecurityRepositoryError: Error, Sendable {
    case unavailable
}

/// Where security data comes from. The domain layer owns this protocol; the
/// data layer implements it, so use cases never know whether the data is made
/// up or fetched from the scanners, the certificate inventory and the audit
/// calendar.
protocol SecurityRepository: Sendable {
    func overview() async throws(SecurityRepositoryError) -> SecurityOverview
}
