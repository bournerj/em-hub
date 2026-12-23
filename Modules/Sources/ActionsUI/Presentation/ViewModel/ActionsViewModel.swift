import ActionsComponent
import DesignSystem
import Foundation
import Observation

/// Where a screen's data has got to.
public enum LoadState<Value: Equatable>: Equatable {
    case loading
    case loaded(Value)
    case failed(LoadFailure)
}

public enum LoadFailure: Equatable, Sendable {
    case unavailable

    init(_ error: ActionsError) {
        self = .unavailable
    }
}

/// What the My actions screen needs from its view model.
public protocol ActionsViewModel: AnyObject, Observable {
    var state: LoadState<ActionsOverview> { get }
    /// Actions being saved as done, so their circles show a spinner.
    var completingIDs: Set<String> { get }
    /// The title of an action that couldn't be marked done, until the next try.
    var failedCompletionTitle: String? { get }
    /// Done actions being opened again, so their buttons show a spinner.
    var reopeningIDs: Set<String> { get }
    /// The title of an action that couldn't be reopened, until the next try.
    var failedReopenTitle: String? { get }
    /// What VoiceOver should say about the last change.
    var announcement: DSAnnouncement? { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
    /// Loads again without a spinner, to show an action that was just added.
    func refresh() async
    /// Marks an action done, takes it off the list and puts it at the top of the done list once that is saved.
    func complete(actionID: String) async
    /// Makes a done action open again and puts it back on the list once that is saved.
    func reopen(actionID: String) async
}

@Observable
final class RealActionsViewModel: ActionsViewModel {
    private(set) var state: LoadState<ActionsOverview> = .loading
    private(set) var completingIDs: Set<String> = []
    private(set) var failedCompletionTitle: String?
    private(set) var reopeningIDs: Set<String> = []
    private(set) var failedReopenTitle: String?
    private(set) var announcement: DSAnnouncement?
    @ObservationIgnored private var announcementCount = 0
    @ObservationIgnored private let loadActions: any LoadActions
    @ObservationIgnored private let completeAction: any CompleteAction
    @ObservationIgnored private let reopenAction: any ReopenAction
    @ObservationIgnored private let now: @Sendable () -> Date

    init(
        loadActions: any LoadActions, completeAction: any CompleteAction, reopenAction: any ReopenAction,
        now: @escaping @Sendable () -> Date = { .now }
    ) {
        self.loadActions = loadActions
        self.completeAction = completeAction
        self.reopenAction = reopenAction
        self.now = now
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        await refresh()
    }

    func refresh() async {
        do {
            state = .loaded(try await loadActions())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }

    func complete(actionID: String) async {
        guard case .loaded(let overview) = state,
              let action = overview.actions.first(where: { $0.id == actionID }),
              !completingIDs.contains(actionID)
        else { return }
        failedCompletionTitle = nil
        failedReopenTitle = nil
        completingIDs.insert(actionID)
        defer { completingIDs.remove(actionID) }
        do {
            try await completeAction(id: actionID)
            let finished = DoneAction(id: action.id, title: action.title, source: action.source, completed: now())
            state = .loaded(ActionsOverview(
                audience: overview.audience, actions: overview.actions.filter { $0.id != actionID },
                done: [finished] + overview.done
            ))
            announce(.completed(action.title))
        } catch {
            failedCompletionTitle = action.title
            announce(.failed(action.title))
        }
    }

    func reopen(actionID: String) async {
        guard case .loaded(let overview) = state,
              let action = overview.done.first(where: { $0.id == actionID }),
              !reopeningIDs.contains(actionID)
        else { return }
        failedCompletionTitle = nil
        failedReopenTitle = nil
        reopeningIDs.insert(actionID)
        defer { reopeningIDs.remove(actionID) }
        do {
            try await reopenAction(id: actionID)
            // The open list needs the action's due date, which only the stored copy has, so ask for it again.
            state = .loaded(try await loadActions())
            announce(.reopened(action.title))
        } catch {
            failedReopenTitle = action.title
            announce(.reopenFailed(action.title))
        }
    }

    private enum Spoken {
        case completed(String), failed(String), reopened(String), reopenFailed(String)
    }

    private func announce(_ spoken: Spoken) {
        announcementCount += 1
        let text = switch spoken {
        case .completed(let title): String(localized: ActionsStrings.completed(title))
        case .failed(let title): String(localized: ActionsStrings.completeFailed(title))
        case .reopened(let title): String(localized: ActionsStrings.reopened(title))
        case .reopenFailed(let title): String(localized: ActionsStrings.reopenFailed(title))
        }
        announcement = DSAnnouncement(id: announcementCount, text: text)
    }
}
