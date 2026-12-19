import Foundation

/// Where engineering data comes from.
public enum EngineeringSource: Sendable {
    /// Made-up data, after a pause for each load so the loading states can be
    /// seen. GitHub and the CI system will be further cases.
    case sample(delay: Duration)
}

/// Wires up this component's internals and exposes only its use cases.
public final class EngineeringComponentAssembler: Sendable {
    public let loadEngineering: any LoadEngineering
    public let loadEngineeringRollup: any LoadEngineeringRollup
    public let loadRepository: any LoadRepository

    public init(source: EngineeringSource) {
        let repository: any EngineeringRepository = switch source {
        case .sample(let delay): SampleEngineeringRepository(delay: delay, now: { .now })
        }
        loadEngineering = LoadEngineeringUseCase(repository: repository)
        loadRepository = LoadRepositoryUseCase(repository: repository)
        let rollupRepository: any EngineeringRollupRepository = switch source {
        case .sample(let delay): SampleEngineeringRollupRepository(delay: delay, now: { .now })
        }
        loadEngineeringRollup = LoadEngineeringRollupUseCase(repository: rollupRepository)
    }
}
