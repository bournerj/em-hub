import Foundation
import LocalStore

/// Where the risk and decision log comes from.
public enum RisksSource: Sendable {
    /// Made-up entries in an in-memory database, after a pause for each load so
    /// the loading state can be seen. For previews and tests.
    case sample(delay: Duration)
    /// The organisation's log, kept in the local database. The team's real log
    /// will be a further case.
    case local(LocalDatabase, delay: Duration)
}

/// Wires up this component's internals and exposes only its use cases.
public final class RisksComponentAssembler: Sendable {
    public let loadRisks: any LoadRisks
    public let changeRiskLevel: any ChangeRiskLevel
    public let addRiskMitigation: any AddRiskMitigation
    public let acknowledgeRisk: any AcknowledgeRisk

    /// - Parameter audience: who is looking; it decides what comes back.
    public init(source: RisksSource, audience: RisksAudience) {
        let repository: any RisksRepository = switch source {
        case .sample(let delay):
            // An in-memory database can only fail to open if the machine is out of memory.
            LocalRisksRepository(database: try! LocalDatabase(), delay: delay)
        case .local(let database, let delay):
            LocalRisksRepository(database: database, delay: delay)
        }
        loadRisks = LoadRisksUseCase(repository: repository, audience: audience)
        changeRiskLevel = ChangeRiskLevelUseCase(repository: repository, audience: audience)
        addRiskMitigation = AddRiskMitigationUseCase(repository: repository, audience: audience)
        acknowledgeRisk = AcknowledgeRiskUseCase(repository: repository, audience: audience)
    }
}
