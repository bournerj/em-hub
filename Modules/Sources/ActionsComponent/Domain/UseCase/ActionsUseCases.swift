import Foundation

/// Loads the viewer's open actions, soonest first, and their recently completed ones, newest first.
public protocol LoadActions: Sendable {
    func callAsFunction() async throws(ActionsError) -> ActionsOverview
}

/// Adds an action to the viewer's own list.
public protocol AddAction: Sendable {
    func callAsFunction(_ action: NewAction) async throws(ActionsError)
}

/// Marks one action done, by the id in the overview.
public protocol CompleteAction: Sendable {
    func callAsFunction(id: String) async throws(ActionsError)
}

/// Makes a done action open again, by the id in the done list. It comes back
/// with its original due date, so it may be late.
public protocol ReopenAction: Sendable {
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
    /// How many completed actions to show; the rest stay in the database.
    static let doneLimit = 20

    func callAsFunction() async throws(ActionsError) -> ActionsOverview {
        do {
            let actions = try await repository.openActions()
            let done = try await repository.doneActions(limit: Self.doneLimit)
            return ActionsOverview(
                audience: audience, actions: actions.sorted { $0.due < $1.due },
                done: done.sorted { $0.completed > $1.completed }
            )
        } catch {
            throw mapped(error)
        }
    }
}

struct AddActionUseCase: AddAction {
    let repository: any ActionsRepository

    func callAsFunction(_ action: NewAction) async throws(ActionsError) {
        do { try await repository.add(action) } catch { throw mapped(error) }
    }
}

struct CompleteActionUseCase: CompleteAction {
    let repository: any ActionsRepository

    func callAsFunction(id: String) async throws(ActionsError) {
        do { try await repository.complete(id: id) } catch { throw mapped(error) }
    }
}

struct ReopenActionUseCase: ReopenAction {
    let repository: any ActionsRepository

    func callAsFunction(id: String) async throws(ActionsError) {
        do { try await repository.reopen(id: id) } catch { throw mapped(error) }
    }
}
