import Foundation

/// Made-up data standing in for the cloud bill and the licence register until
/// they are connected. It waits `delay` before each load.
struct SampleFinanceRepository: FinanceRepository {
    let delay: Duration
    let now: @Sendable () -> Date

    func overview() async throws(FinanceRepositoryError) -> FinanceOverview {
        try? await Task.sleep(for: delay)
        return SampleFinanceData.overview(now: now())
    }

    func serviceRecord(id: String) async throws(FinanceRepositoryError) -> ServiceRecord {
        try? await Task.sleep(for: delay)
        guard let record = SampleFinanceData.records(now: now()).first(where: { $0.id == id }) else { throw .notFound }
        return record
    }
}
