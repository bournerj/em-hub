import Foundation

enum FinanceRepositoryError: Error, Sendable {
    case notFound
    case unavailable
}

/// Where finance data comes from. The domain layer owns this protocol; the
/// data layer implements it, so use cases never know whether the data is made
/// up or fetched from the cloud bill and the licence register.
protocol FinanceRepository: Sendable {
    func overview() async throws(FinanceRepositoryError) -> FinanceOverview
    func serviceRecord(id: String) async throws(FinanceRepositoryError) -> ServiceRecord
}
