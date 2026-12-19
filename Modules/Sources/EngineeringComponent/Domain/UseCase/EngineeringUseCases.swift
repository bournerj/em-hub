import Foundation

/// Loads the Engineering screen's data.
public protocol LoadEngineering: Sendable {
    func callAsFunction() async throws(EngineeringError) -> EngineeringOverview
}

/// Loads one repository, by the id in the overview.
public protocol LoadRepository: Sendable {
    func callAsFunction(id: String) async throws(EngineeringError) -> RepositoryDetail
}

private func mapped(_ error: EngineeringRepositoryError) -> EngineeringError {
    switch error {
    case .notFound: .notFound
    case .unavailable: .unavailable
    }
}

struct LoadEngineeringUseCase: LoadEngineering {
    let repository: any EngineeringRepository

    func callAsFunction() async throws(EngineeringError) -> EngineeringOverview {
        do { return try await repository.overview() } catch { throw mapped(error) }
    }
}

struct LoadRepositoryUseCase: LoadRepository {
    let repository: any EngineeringRepository

    func callAsFunction(id: String) async throws(EngineeringError) -> RepositoryDetail {
        do { return try await repository.repository(id: id) } catch { throw mapped(error) }
    }
}
