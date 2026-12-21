import Foundation

/// Where people data comes from.
public enum PeopleSource: Sendable {
    /// Made-up data, after a pause for each load so the loading states can be
    /// seen. The HR system will be a further case.
    case sample(delay: Duration)
}

/// Wires up this component's internals and exposes only its use cases.
public final class PeopleComponentAssembler: Sendable {
    public let loadPeople: any LoadPeople
    public let loadPeopleRollup: any LoadPeopleRollup
    public let loadPerson: any LoadPerson

    /// - Parameter audience: who is looking. An engineering manager gets only their
    ///   own team. Anyone else gets `.notPermitted` for personal information.
    public init(source: PeopleSource, audience: PeopleAudience) {
        let repository: any PeopleRepository = switch source {
        case .sample(let delay): SamplePeopleRepository(delay: delay, now: { .now })
        }
        loadPeople = LoadPeopleUseCase(repository: repository, audience: audience)
        loadPerson = LoadPersonUseCase(repository: repository, audience: audience)
        let rollupRepository: any PeopleRollupRepository = switch source {
        case .sample(let delay): SamplePeopleRollupRepository(delay: delay, now: { .now })
        }
        loadPeopleRollup = LoadPeopleRollupUseCase(repository: rollupRepository)
    }
}
