import Foundation

/// Where delivery data comes from.
public enum DeliverySource: Sendable {
    /// Made-up data, after a pause for each load so the loading state can be
    /// seen. Jira will be a further case.
    case sample(delay: Duration)
}

/// Wires up this component's internals and exposes only its use cases.
public final class DeliveryComponentAssembler: Sendable {
    public let loadDelivery: any LoadDelivery
    public let loadDeliveryRollup: any LoadDeliveryRollup

    public init(source: DeliverySource) {
        let repository: any DeliveryRepository = switch source {
        case .sample(let delay): SampleDeliveryRepository(delay: delay, now: { .now })
        }
        loadDelivery = LoadDeliveryUseCase(repository: repository)
        let rollupRepository: any DeliveryRollupRepository = switch source {
        case .sample(let delay): SampleDeliveryRollupRepository(delay: delay, now: { .now })
        }
        loadDeliveryRollup = LoadDeliveryRollupUseCase(repository: rollupRepository)
    }
}
