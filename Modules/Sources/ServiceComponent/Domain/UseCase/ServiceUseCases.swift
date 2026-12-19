import Foundation

/// Loads the Service screen's data.
public protocol LoadService: Sendable {
    func callAsFunction() async throws(ServiceError) -> ServiceOverview
}

/// Loads one incident, by the id in the overview.
public protocol LoadIncident: Sendable {
    func callAsFunction(id: String) async throws(ServiceError) -> IncidentDetail
}

private func mapped(_ error: ServiceRepositoryError) -> ServiceError {
    switch error {
    case .notFound: .notFound
    case .unavailable: .unavailable
    }
}

struct LoadServiceUseCase: LoadService {
    let repository: any ServiceRepository

    func callAsFunction() async throws(ServiceError) -> ServiceOverview {
        do { return try await repository.overview() } catch { throw mapped(error) }
    }
}

struct LoadIncidentUseCase: LoadIncident {
    let repository: any ServiceRepository

    func callAsFunction(id: String) async throws(ServiceError) -> IncidentDetail {
        do { return try await repository.incident(id: id) } catch { throw mapped(error) }
    }
}
