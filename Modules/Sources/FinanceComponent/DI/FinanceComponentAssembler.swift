import Foundation
import LocalStore

/// Where finance data comes from.
public enum FinanceSource: Sendable {
    /// Made-up data, after a pause for each load so the loading states can be
    /// seen. The cloud bill and the licence register will be further cases.
    case sample(delay: Duration)
    /// Daily costs kept as measurements in the local database, so the history
    /// builds up from one launch to the next. The rest is made up.
    case local(LocalDatabase, delay: Duration)
}

/// Wires up this component's internals and exposes only its use cases.
public final class FinanceComponentAssembler: Sendable {
    public let loadFinance: any LoadFinance
    public let loadFinanceRollup: any LoadFinanceRollup
    public let loadServiceRecord: any LoadServiceRecord

    public init(source: FinanceSource) {
        let repository: any FinanceRepository = switch source {
        case .sample(let delay): SampleFinanceRepository(delay: delay, now: { .now })
        case .local(let database, let delay): LocalFinanceRepository(database: database, delay: delay)
        }
        loadFinance = LoadFinanceUseCase(repository: repository)
        loadServiceRecord = LoadServiceRecordUseCase(repository: repository)
        let rollupRepository: any FinanceRollupRepository = switch source {
        case .sample(let delay), .local(_, let delay): SampleFinanceRollupRepository(delay: delay, now: { .now })
        }
        loadFinanceRollup = LoadFinanceRollupUseCase(repository: rollupRepository)
    }
}
