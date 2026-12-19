import Foundation

/// Loads the viewer's open actions, soonest first.
public protocol LoadActions: Sendable {
    func callAsFunction() async throws(ActionsError) -> ActionsOverview
}

/// Marks one action done, by the id in the overview.
public protocol CompleteAction: Sendable {
    func callAsFunction(id: String) async throws(ActionsError)
}

private func mapped(_ error: ActionsRepositoryError) -> ActionsError {
    switch error {
    case .unavailable: .unavailable
    case .notFound: .notFound
    }
}

struct LoadActionsUseCase: LoadActions {
    let repository: any ActionsRepository
    let audience: ActionsAudience

    func callAsFunction() async throws(ActionsError) -> ActionsOverview {
        do {
            let actions = try await repository.openActions()
            return ActionsOverview(audience: audience, actions: actions.sorted { $0.due < $1.due })
        } catch {
            throw mapped(error)
        }
    }
}

struct CompleteActionUseCase: CompleteAction {
    let repository: any ActionsRepository

    func callAsFunction(id: String) async throws(ActionsError) {
        do { try await repository.complete(id: id) } catch { throw mapped(error) }
    }
}
