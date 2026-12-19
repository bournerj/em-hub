import Foundation

/// Where the risk and decision log comes from.
public enum RisksSource: Sendable {
    /// Made-up data, after a pause for each load so the loading state can be
    /// seen. The team's real log will be a further case.
    case sample(delay: Duration)
}

/// Wires up this component's internals and exposes only its use cases.
public final class RisksComponentAssembler: Sendable {
    public let loadRisks: any LoadRisks

    /// - Parameter audience: who is looking; it decides what comes back.
    public init(source: RisksSource, audience: RisksAudience) {
        let repository: any RisksRepository = switch source {
        case .sample(let delay): SampleRisksRepository(delay: delay, now: { .now })
        }
        loadRisks = LoadRisksUseCase(repository: repository, audience: audience)
    }
}
