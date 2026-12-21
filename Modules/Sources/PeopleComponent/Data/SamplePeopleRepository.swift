import Foundation

/// Made-up data standing in for the HR system and the manager's own notes
/// until they are connected. It waits `delay` before each load.
struct SamplePeopleRepository: PeopleRepository {
    let delay: Duration
    let now: @Sendable () -> Date

    func overview(team: String) async throws(PeopleRepositoryError) -> PeopleOverview {
        try? await Task.sleep(for: delay)
        return SamplePeopleData.overview(now: now(), team: team)
    }

    func person(id: String) async throws(PeopleRepositoryError) -> Person {
        try? await Task.sleep(for: delay)
        guard let person = SamplePeopleData.people(now: now()).first(where: { $0.id == id }) else { throw .notFound }
        return person
    }
}
