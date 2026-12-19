import Foundation

enum ActionsRepositoryError: Error, Sendable {
    case unavailable
    case notFound
}

/// Where the viewer's own actions come from and where completing one is saved.
protocol ActionsRepository: Sendable {
    func openActions() async throws(ActionsRepositoryError) -> [OpenAction]
    func complete(id: String) async throws(ActionsRepositoryError)
}
