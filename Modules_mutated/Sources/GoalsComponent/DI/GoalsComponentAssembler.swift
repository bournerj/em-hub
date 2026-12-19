import Foundation

/// Where objectives come from.
public enum GoalsSource: Sendable {
    /// Made-up data, after a pause for each load so the loading state can be
    /// seen. The objectives tool will be a further case.
    case sample(delay: Duration)
}

/// Wires up this component's internals and exposes only its use cases.
public final class GoalsComponentAssembler: Sendable {
    public let loadGoals: any LoadGoals

    /// - Parameter audience: who is looking; it decides what comes back.
    public init(source: GoalsSource, audience: GoalsAudience) {
        let repository: any GoalsRepository = switch source {
        case .sample(let delay): SampleGoalsRepository(delay: delay, now: { .now })
        }
        loadGoals = LoadGoalsUseCase(repository: repository, audience: audience)
    }
}
