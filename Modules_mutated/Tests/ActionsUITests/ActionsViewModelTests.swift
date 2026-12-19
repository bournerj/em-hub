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

private let first = OpenAction(id: "a1", title: "First", source: .escalation, due: .now, dueIn: .zero)
private let second = OpenAction(id: "a2", title: "Second", source: .area(.people), due: .now, dueIn: .seconds(86400))
private let overview = ActionsOverview(audience: .engineeringManager, actions: [first, second])

@MainActor
struct ActionsViewModelTests {
    private func viewModel(fails: Bool = false) -> RealActionsViewModel {
        RealActionsViewModel(loadActions: StubLoadActions(result: .success(overview)), completeAction: StubCompleteAction(fails: fails))
    }

    @Test func startsLoadingThenShowsTheOverview() async {
        let viewModel = viewModel()
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func showsAFailure() async {
        let viewModel = RealActionsViewModel(
            loadActions: StubLoadActions(result: .failure(.unavailable)), completeAction: StubCompleteAction()
        )
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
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
        #expect(viewModel.state == .loaded(ActionsOverview(audience: .engineeringManager, actions: [second])))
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

    @Test func eachAnnouncementIsDistinct() async {
        let viewModel = viewModel()
        await viewModel.load()
        await viewModel.complete(actionID: "a1")
        let firstID = viewModel.announcement?.id
        await viewModel.complete(actionID: "a2")
        #expect(viewModel.announcement?.id != firstID)
    }
}
