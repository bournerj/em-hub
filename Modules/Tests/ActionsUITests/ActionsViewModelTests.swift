import ActionsComponent
import Foundation
import Testing

@testable import ActionsUI

private struct StubLoadActions: LoadActions {
    var result: Result<ActionsOverview, ActionsError>

    func callAsFunction() async throws(ActionsError) -> ActionsOverview {
        try result.get()
    }
}

private struct StubCompleteAction: CompleteAction {
    var fails = false

    func callAsFunction(id: String) async throws(ActionsError) {
        if fails { throw .unavailable }
    }
}

private struct StubReopenAction: ReopenAction {
    var fails = false
    var onReopen: @Sendable (String) -> Void = { _ in }

    func callAsFunction(id: String) async throws(ActionsError) {
        if fails { throw .unavailable }
        onReopen(id)
    }
}

/// Answers with the overview it was given, which a test can change when a stubbed save happens.
private final class MutableLoad: LoadActions, @unchecked Sendable {
    var overview: ActionsOverview
    init(_ overview: ActionsOverview) { self.overview = overview }

    func callAsFunction() async throws(ActionsError) -> ActionsOverview { overview }
}

private let first = OpenAction(id: "a1", title: "First", source: .escalation, due: .now, dueIn: .zero)
private let second = OpenAction(id: "a2", title: "Second", source: .area(.people), due: .now, dueIn: .seconds(86400))
private let finishedEarlier = DoneAction(id: "d0", title: "Earlier", source: .area(.goals), completed: .distantPast)
private let overview = ActionsOverview(audience: .engineeringManager(team: "Payments"), actions: [first, second], done: [finishedEarlier])
private nonisolated let completedAt = Date(timeIntervalSince1970: 1_800_000_000)

@MainActor
struct ActionsViewModelTests {
    private func viewModel(fails: Bool = false) -> RealActionsViewModel {
        RealActionsViewModel(
            loadActions: StubLoadActions(result: .success(overview)), completeAction: StubCompleteAction(fails: fails),
            reopenAction: StubReopenAction(), now: { completedAt }
        )
    }

    @Test func startsLoadingThenShowsTheOverview() async {
        let viewModel = viewModel()
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func showsAFailure() async {
        let viewModel = RealActionsViewModel(
            loadActions: StubLoadActions(result: .failure(.unavailable)), completeAction: StubCompleteAction(),
            reopenAction: StubReopenAction()
        )
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }

    @Test func refreshingShowsWhatIsThereNow() async {
        let load = MutableLoad(overview)
        let viewModel = RealActionsViewModel(loadActions: load, completeAction: StubCompleteAction(), reopenAction: StubReopenAction())
        await viewModel.load()
        load.overview = ActionsOverview(audience: overview.audience, actions: [second])
        await viewModel.refresh()
        #expect(viewModel.state == .loaded(load.overview))
    }

    @Test func loadingTwiceDoesNotGoBackToLoading() async {
        let viewModel = viewModel()
        await viewModel.load()
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func completingAnActionRemovesItAndAnnouncesIt() async {
        let viewModel = viewModel()
        await viewModel.load()
        await viewModel.complete(actionID: "a1")
        let finished = DoneAction(id: "a1", title: "First", source: .escalation, completed: completedAt)
        #expect(viewModel.state == .loaded(
            ActionsOverview(audience: .engineeringManager(team: "Payments"), actions: [second], done: [finished, finishedEarlier])
        ))
        #expect(viewModel.announcement?.text == "Done: First")
        #expect(viewModel.completingIDs.isEmpty)
        #expect(viewModel.failedCompletionTitle == nil)
    }

    @Test func aFailedCompletionKeepsTheActionAndSaysSo() async {
        let viewModel = viewModel(fails: true)
        await viewModel.load()
        await viewModel.complete(actionID: "a1")
        #expect(viewModel.state == .loaded(overview))
        #expect(viewModel.failedCompletionTitle == "First")
        #expect(viewModel.announcement?.text == "Couldn't mark done: First")
        #expect(viewModel.completingIDs.isEmpty)
    }

    @Test func theNewestDoneActionGoesAtTheTop() async {
        let viewModel = viewModel()
        await viewModel.load()
        await viewModel.complete(actionID: "a2")
        guard case .loaded(let loaded) = viewModel.state else {
            Issue.record("not loaded")
            return
        }
        #expect(loaded.done.map(\.id) == ["a2", "d0"])
    }

    @Test func aFailedCompletionLeavesTheDoneListAlone() async {
        let viewModel = viewModel(fails: true)
        await viewModel.load()
        await viewModel.complete(actionID: "a1")
        guard case .loaded(let loaded) = viewModel.state else {
            Issue.record("not loaded")
            return
        }
        #expect(loaded.done == [finishedEarlier])
    }

    @Test func eachAnnouncementIsDistinct() async {
        let viewModel = viewModel()
        await viewModel.load()
        await viewModel.complete(actionID: "a1")
        let firstID = viewModel.announcement?.id
        await viewModel.complete(actionID: "a2")
        #expect(viewModel.announcement?.id != firstID)
    }

    @Test func reopeningPutsTheActionBackOnTheOpenList() async {
        let reopened = OpenAction(id: "d0", title: "Earlier", source: .area(.goals), due: .now, dueIn: .seconds(-86400))
        let after = ActionsOverview(audience: .engineeringManager(team: "Payments"), actions: [reopened, first, second], done: [])
        let load = MutableLoad(overview)
        let viewModel = RealActionsViewModel(
            loadActions: load, completeAction: StubCompleteAction(),
            reopenAction: StubReopenAction(onReopen: { _ in load.overview = after }), now: { completedAt }
        )
        await viewModel.load()
        await viewModel.reopen(actionID: "d0")
        #expect(viewModel.state == .loaded(after))
        #expect(viewModel.announcement?.text == "Reopened: Earlier")
        #expect(viewModel.reopeningIDs.isEmpty)
        #expect(viewModel.failedReopenTitle == nil)
    }

    @Test func aFailedReopenKeepsTheDoneActionAndSaysSo() async {
        let viewModel = RealActionsViewModel(
            loadActions: StubLoadActions(result: .success(overview)), completeAction: StubCompleteAction(),
            reopenAction: StubReopenAction(fails: true), now: { completedAt }
        )
        await viewModel.load()
        await viewModel.reopen(actionID: "d0")
        #expect(viewModel.state == .loaded(overview))
        #expect(viewModel.failedReopenTitle == "Earlier")
        #expect(viewModel.announcement?.text == "Couldn't reopen: Earlier")
        #expect(viewModel.reopeningIDs.isEmpty)
    }

    @Test func reopeningSomethingNotInTheDoneListDoesNothing() async {
        let viewModel = viewModel()
        await viewModel.load()
        await viewModel.reopen(actionID: "a1")
        #expect(viewModel.state == .loaded(overview))
        #expect(viewModel.announcement == nil)
    }

    @Test func startingAnotherChangeClearsAnOldReopenFailure() async {
        let viewModel = RealActionsViewModel(
            loadActions: StubLoadActions(result: .success(overview)), completeAction: StubCompleteAction(),
            reopenAction: StubReopenAction(fails: true), now: { completedAt }
        )
        await viewModel.load()
        await viewModel.reopen(actionID: "d0")
        await viewModel.complete(actionID: "a1")
        #expect(viewModel.failedReopenTitle == nil)
    }
}
