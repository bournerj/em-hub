import Foundation

enum ActionsRepositoryError: Error, Sendable {
    case unavailable
    case notFound
}

/// Where the viewer's own actions come from and where completing one is saved.
protocol ActionsRepository: Sendable {
    func openActions() async throws(ActionsRepositoryError) -> [OpenAction]
    /// The most recently completed actions, newest first, at most `limit`.
    func doneActions(limit: Int) async throws(ActionsRepositoryError) -> [DoneAction]
    func complete(id: String) async throws(ActionsRepositoryError)
    /// Makes a done action open again, with its original due date.
    func reopen(id: String) async throws(ActionsRepositoryError)
}
