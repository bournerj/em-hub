import Foundation

/// Loads the People screen's data: the engineering manager's own team. Throws
/// `.notPermitted` for anyone but an engineering manager, so personal information never reaches another view.
public protocol LoadPeople: Sendable {
    func callAsFunction() async throws(PeopleError) -> PeopleOverview
}

/// Loads one person's record, by the id in the overview. Same rule as
/// `LoadPeople`. Someone in another team is `.notFound`, the same as someone who
/// doesn't exist, so the answer gives nothing away.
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
        guard case .engineeringManager(let team) = audience else { throw .notPermitted }
        do { return try await repository.overview(team: team) } catch { throw mapped(error) }
    }
}

struct LoadPersonUseCase: LoadPerson {
    let repository: any PeopleRepository
    let audience: PeopleAudience

    func callAsFunction(id: String) async throws(PeopleError) -> Person {
        guard case .engineeringManager(let team) = audience else { throw .notPermitted }
        let person: Person
        do { person = try await repository.person(id: id) } catch { throw mapped(error) }
        guard person.team == team else { throw .notFound }
        return person
    }
}
