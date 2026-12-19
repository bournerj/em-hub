import Foundation

/// Where service data comes from.
public enum ServiceSource: Sendable {
    /// Made-up data, after a pause for each load so the loading states can be
    /// seen. The support desk, monitoring and the incident tracker will be
    /// further cases.
    case sample(delay: Duration)
}

/// Wires up this component's internals and exposes only its use cases.
public final class ServiceComponentAssembler: Sendable {
    public let loadService: any LoadService
    public let loadServiceRollup: any LoadServiceRollup
    public let loadIncident: any LoadIncident

    public init(source: ServiceSource) {
        let repository: any ServiceRepository = switch source {
        case .sample(let delay): SampleServiceRepository(delay: delay, now: { .now })
        }
        loadService = LoadServiceUseCase(repository: repository)
        loadIncident = LoadIncidentUseCase(repository: repository)
        let rollupRepository: any ServiceRollupRepository = switch source {
        case .sample(let delay): SampleServiceRollupRepository(delay: delay, now: { .now })
        }
        loadServiceRollup = LoadServiceRollupUseCase(repository: rollupRepository)
    }
}
