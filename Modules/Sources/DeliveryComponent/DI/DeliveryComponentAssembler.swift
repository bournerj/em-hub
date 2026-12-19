import Foundation
import LocalStore

/// Where delivery data comes from.
public enum DeliverySource: Sendable {
    /// Made-up data in an in-memory database, after a pause for each load so
    /// the loading state can be seen. For previews and tests.
    case sample(delay: Duration)
    /// Lead time kept as measurements in the local database, so the history
    /// builds up from one launch to the next. The rest is made up. Jira will be
    /// a further case.
    case local(LocalDatabase, delay: Duration)
}

/// Wires up this component's internals and exposes only its use cases.
public final class DeliveryComponentAssembler: Sendable {
    public let loadDelivery: any LoadDelivery
    public let loadDeliveryRollup: any LoadDeliveryRollup

    public init(source: DeliverySource) {
        let repository: any DeliveryRepository = switch source {
        case .sample(let delay):
            // An in-memory database can only fail to open if the machine is out of memory.
            LocalDeliveryRepository(database: try! LocalDatabase(), delay: delay)
        case .local(let database, let delay): LocalDeliveryRepository(database: database, delay: delay)
        }
        loadDelivery = LoadDeliveryUseCase(repository: repository)
        let rollupRepository: any DeliveryRollupRepository = switch source {
        case .sample(let delay), .local(_, let delay): SampleDeliveryRollupRepository(delay: delay, now: { .now })
        }
        loadDeliveryRollup = LoadDeliveryRollupUseCase(repository: rollupRepository)
    }
}
