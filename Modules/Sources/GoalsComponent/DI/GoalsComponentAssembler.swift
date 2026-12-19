import Foundation
import LocalStore

/// Where objectives come from.
public enum GoalsSource: Sendable {
    /// Made-up objectives in an in-memory database, after a pause for each load
    /// so the loading state can be seen. For previews and tests.
    case sample(delay: Duration)
    /// The organisation's objectives, kept in the local database. The
    /// objectives tool will be a further case.
    case local(LocalDatabase, delay: Duration)
}

/// Wires up this component's internals and exposes only its use cases.
public final class GoalsComponentAssembler: Sendable {
    public let loadGoals: any LoadGoals

    /// - Parameter audience: who is looking; it decides what comes back.
    public init(source: GoalsSource, audience: GoalsAudience) {
        let repository: any GoalsRepository = switch source {
        case .sample(let delay):
            // An in-memory database can only fail to open if the machine is out of memory.
            LocalGoalsRepository(database: try! LocalDatabase(), delay: delay)
        case .local(let database, let delay):
            LocalGoalsRepository(database: database, delay: delay)
        }
        loadGoals = LoadGoalsUseCase(repository: repository, audience: audience)
    }
}
