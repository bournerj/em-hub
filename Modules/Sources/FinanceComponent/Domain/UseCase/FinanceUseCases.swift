import Foundation

/// Loads the Finance screen's data.
public protocol LoadFinance: Sendable {
    func callAsFunction() async throws(FinanceError) -> FinanceOverview
}

/// Loads one service's cost and health, by the id in the overview.
public protocol LoadServiceRecord: Sendable {
    func callAsFunction(id: String) async throws(FinanceError) -> ServiceRecord
}

private func mapped(_ error: FinanceRepositoryError) -> FinanceError {
    switch error {
    case .notFound: .notFound
    case .unavailable: .unavailable
    }
}

struct LoadFinanceUseCase: LoadFinance {
    let repository: any FinanceRepository

    func callAsFunction() async throws(FinanceError) -> FinanceOverview {
        do { return try await repository.overview() } catch { throw mapped(error) }
    }
}

struct LoadServiceRecordUseCase: LoadServiceRecord {
    let repository: any FinanceRepository

    func callAsFunction(id: String) async throws(FinanceError) -> ServiceRecord {
        do { return try await repository.serviceRecord(id: id) } catch { throw mapped(error) }
    }
}
