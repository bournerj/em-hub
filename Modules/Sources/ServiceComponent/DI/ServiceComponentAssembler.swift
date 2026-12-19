import Foundation
import LocalStore

/// Where service data comes from.
public enum ServiceSource: Sendable {
    /// Made-up data in an in-memory database, after a pause for each load so
    /// the loading states can be seen. For previews and tests.
    case sample(delay: Duration)
    /// Website downtime kept as measurements in the local database, so the
    /// history builds up from one launch to the next. The rest is made up. The
    /// support desk, monitoring and the incident tracker will be further cases.
    case local(LocalDatabase, delay: Duration)
}

/// Wires up this component's internals and exposes only its use cases.
public final class ServiceComponentAssembler: Sendable {
    public let loadService: any LoadService
    public let loadServiceRollup: any LoadServiceRollup
    public let loadIncident: any LoadIncident

    public init(source: ServiceSource) {
        let repository: any ServiceRepository = switch source {
        case .sample(let delay):
            // An in-memory database can only fail to open if the machine is out of memory.
            LocalServiceRepository(database: try! LocalDatabase(), delay: delay)
        case .local(let database, let delay): LocalServiceRepository(database: database, delay: delay)
        }
        loadService = LoadServiceUseCase(repository: repository)
        loadIncident = LoadIncidentUseCase(repository: repository)
        let rollupRepository: any ServiceRollupRepository = switch source {
        case .sample(let delay), .local(_, let delay): SampleServiceRollupRepository(delay: delay, now: { .now })
        }
        loadServiceRollup = LoadServiceRollupUseCase(repository: rollupRepository)
    }
}
