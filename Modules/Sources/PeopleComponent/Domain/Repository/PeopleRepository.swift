import Foundation

enum PeopleRepositoryError: Error, Sendable {
    case notFound
    case unavailable
}

/// Where people data comes from. The domain layer owns this protocol; the data
/// layer implements it, so use cases never know whether the data is made up or
/// fetched from the HR system and the manager's own notes.
protocol PeopleRepository: Sendable {
    /// Only the people in this team, and figures worked out from them.
    func overview(team: String) async throws(PeopleRepositoryError) -> PeopleOverview
    func person(id: String) async throws(PeopleRepositoryError) -> Person
}
