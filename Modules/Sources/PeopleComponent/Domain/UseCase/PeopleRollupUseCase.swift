import Foundation

/// Loads people across every team, for the Head of Engineering.
public protocol LoadPeopleRollup: Sendable {
    func callAsFunction() async throws(PeopleError) -> PeopleRollup
}

struct LoadPeopleRollupUseCase: LoadPeopleRollup {
    let repository: any PeopleRollupRepository

    func callAsFunction() async throws(PeopleError) -> PeopleRollup {
        do { return try await repository.rollup() } catch { throw .unavailable }
    }
}
