import Foundation
import LocalStore

/// Where Today's data comes from.
public enum TodaySource: Sendable {
    /// Made-up figures and items, after a pause for each load and action so the
    /// loading states can be seen, with escalations kept in an in-memory database
    /// and signed in as the first made-up manager. For previews and tests.
    case sample(delay: Duration)
    /// Made-up figures and items, with escalations kept in the local database so
    /// every account sees the same conversations.
    case local(LocalDatabase, identity: TodayIdentity, delay: Duration)
}

/// Wires up this component's internals and exposes only its use cases.
/// The repository and use case types stay `internal` to the module.
public final class TodayComponentAssembler: Sendable {
    public let observeToday: any ObserveToday
    public let refreshToday: any RefreshToday
    /// For an engineering manager.
    public let observeAttentionCount: any ObserveAttentionCount
    /// For the Head of Engineering.
    public let observeHeadAttentionCount: any ObserveAttentionCount
    public let escalateItem: any EscalateItem
    public let replyToEscalation: any ReplyToEscalation
    public let loadTodayRollup: any LoadTodayRollup
    public let acknowledgeHeadItem: any AcknowledgeHeadItem
    public let replyToHeadItem: any ReplyToHeadItem

    public init(source: TodaySource) {
        let database: LocalDatabase
        let identity: TodayIdentity
        let delay: Duration
        switch source {
        case .sample(let sampleDelay):
            // An in-memory database can only fail to open if the machine is out of memory.
            database = try! LocalDatabase()
            identity = .sampleManager
            delay = sampleDelay
        case .local(let localDatabase, let localIdentity, let localDelay):
            database = localDatabase
            identity = localIdentity
            delay = localDelay
        }
        let escalations = EscalationStore(database: database)
        let repository: any TodayRepository = SampleTodayRepository(
            delay: delay, now: { .now }, escalations: escalations, identity: identity
        )
        observeToday = ObserveTodayUseCase(repository: repository)
        refreshToday = RefreshTodayUseCase(repository: repository)
        observeAttentionCount = ObserveAttentionCountUseCase(repository: repository)
        escalateItem = EscalateItemUseCase(repository: repository)
        replyToEscalation = ReplyToEscalationUseCase(repository: repository)
        let rollupRepository: any TodayRollupRepository = SampleTodayRollupRepository(
            delay: delay, now: { .now }, escalations: escalations, identity: identity
        )
        observeHeadAttentionCount = ObserveHeadAttentionCountUseCase(repository: rollupRepository)
        loadTodayRollup = LoadTodayRollupUseCase(repository: rollupRepository)
        acknowledgeHeadItem = AcknowledgeHeadItemUseCase(repository: rollupRepository)
        replyToHeadItem = ReplyToHeadItemUseCase(repository: rollupRepository)
    }
}
