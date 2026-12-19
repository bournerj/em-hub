import Foundation

/// Loads the People screen's data. Throws `.notPermitted` for anyone but the
/// engineering manager, so personal information never reaches another view.
public protocol LoadPeople: Sendable {
    func callAsFunction() async throws(PeopleError) -> PeopleOverview
}

/// Loads one person's record, by the id in the overview. Same rule as `LoadPeople`.
public protocol LoadPerson: Sendable {
    func callAsFunction(id: String) async throws(PeopleError) -> Person
}

private func mapped(_ error: PeopleRepositoryError) -> PeopleError {
    switch error {
    case .notFound: .notFound
    case .unavailable: .unavailable
    }
}

struct LoadPeopleUseCase: LoadPeople {
    let repository: any PeopleRepository
    let audience: PeopleAudience

    func callAsFunction() async throws(PeopleError) -> PeopleOverview {
        guard audience == .engineeringManager else { throw .notPermitted }
        do { return try await repository.overview() } catch { throw mapped(error) }
    }
}

struct LoadPersonUseCase: LoadPerson {
    let repository: any PeopleRepository
    let audience: PeopleAudience

    func callAsFunction(id: String) async throws(PeopleError) -> Person {
        guard audience == .engineeringManager else { throw .notPermitted }
        do { return try await repository.person(id: id) } catch { throw mapped(error) }
    }
}
