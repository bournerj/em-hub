import Foundation
import LocalStore

/// Where the viewer's actions come from.
public enum ActionsSource: Sendable {
    /// Made-up actions in an in-memory database, after a pause for each call so
    /// the loading states can be seen. For previews and tests.
    case sample(delay: Duration)
    /// The account's own actions, kept in the local database.
    case local(LocalDatabase, accountID: String, delay: Duration)
}

/// Wires up this component's internals and exposes only its use cases.
public final class ActionsComponentAssembler: Sendable {
    public let loadActions: any LoadActions
    public let addAction: any AddAction
    public let completeAction: any CompleteAction
    public let reopenAction: any ReopenAction

    /// - Parameter audience: who is looking; it decides whose list this is.
    public init(source: ActionsSource, audience: ActionsAudience) {
        let repository: any ActionsRepository = switch source {
        case .sample(let delay):
            // An in-memory database can only fail to open if the machine is out of memory.
            LocalActionsRepository(database: try! LocalDatabase(), ownerID: "sample", audience: audience, delay: delay)
        case .local(let database, let accountID, let delay):
            LocalActionsRepository(database: database, ownerID: accountID, audience: audience, delay: delay)
        }
        loadActions = LoadActionsUseCase(repository: repository, audience: audience)
        addAction = AddActionUseCase(repository: repository)
        completeAction = CompleteActionUseCase(repository: repository)
        reopenAction = ReopenActionUseCase(repository: repository)
    }
}
