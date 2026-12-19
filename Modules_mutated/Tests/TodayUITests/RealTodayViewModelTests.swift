import Foundation
import Testing
import TodayComponent

@testable import TodayUI

/// Test doubles for the use cases the view model depends on.
private struct StubObserveToday: ObserveToday {
    let states: [TodayState]

    func callAsFunction() -> AsyncStream<TodayState> {
        AsyncStream { continuation in
            for state in states { continuation.yield(state) }
            continuation.finish()
        }
    }
}

private struct StubRefreshToday: RefreshToday {
    func callAsFunction() async {}
}

private struct StubEscalateItem: EscalateItem {
    var error: EscalateItemError?

    func callAsFunction(itemID: String, note: String) async throws(EscalateItemError) {
        if let error { throw error }
    }
}

private let item = AttentionItem(
    id: "a", level: .now, area: .service, title: "Ticket breaches SLA", detail: "d", summary: "s",
    owner: .you, waiting: nil, facts: []
)
private let loaded = TodayState.loaded(TodaySnapshot(date: .distantPast, stats: [], items: [item]))

private struct StubReplyToEscalation: ReplyToEscalation {
    var error: ReplyToEscalationError?

    func callAsFunction(itemID: String, text: String) async throws(ReplyToEscalationError) {
        if let error { throw error }
    }
}

@MainActor
struct RealTodayViewModelTests {
    private func makeViewModel(
        states: [TodayState] = [.loading, loaded],
        escalateError: EscalateItemError? = nil,
        replyError: ReplyToEscalationError? = nil
    ) -> RealTodayViewModel {
        RealTodayViewModel(
            observeToday: StubObserveToday(states: states),
            refreshToday: StubRefreshToday(),
            escalateItem: StubEscalateItem(error: escalateError),
            replyToEscalation: StubReplyToEscalation(error: replyError)
        )
    }

    @Test func followsTheStatesTheComponentReports() async {
        let viewModel = makeViewModel()
        #expect(viewModel.state.today == .loading)
        await viewModel.observeToday()
        #expect(viewModel.state.today == loaded)
    }

    @Test func showsAFailure() async {
        let viewModel = makeViewModel(states: [.loading, .failed])
        await viewModel.observeToday()
        #expect(viewModel.state.today == .failed)
    }

    @Test func selectingAnItemOpensItAndClearsTheNote() async {
        let viewModel = makeViewModel()
        await viewModel.observeToday()
        viewModel.select(itemID: "a")
        viewModel.updateNote("Draft")
        #expect(viewModel.state.selectedItem == item)
        viewModel.select(itemID: nil)
        #expect(viewModel.state.selectedItem == nil)
        viewModel.select(itemID: "a")
        #expect(viewModel.state.note.isEmpty)
    }

    @Test func escalatingClearsTheNoteAndAnnouncesIt() async {
        let viewModel = makeViewModel()
        await viewModel.observeToday()
        viewModel.select(itemID: "a")
        viewModel.updateNote("Need help")
        await viewModel.escalate()
        #expect(viewModel.state.note.isEmpty)
        #expect(viewModel.state.escalationFailure == nil)
        #expect(viewModel.state.isEscalating == false)
        #expect(viewModel.state.announcement?.kind == .itemEscalated)
        #expect(viewModel.state.announcement?.subject == "Ticket breaches SLA")
    }

    @Test func aFailedEscalationKeepsTheNoteAndSaysWhy() async {
        let viewModel = makeViewModel(escalateError: .unavailable)
        await viewModel.observeToday()
        viewModel.select(itemID: "a")
        viewModel.updateNote("Need help")
        await viewModel.escalate()
        #expect(viewModel.state.note == "Need help")
        #expect(viewModel.state.escalationFailure == .unavailable)
        #expect(viewModel.state.announcement == nil)
    }

    @Test func escalatingWithNothingSelectedDoesNothing() async {
        let viewModel = makeViewModel()
        await viewModel.observeToday()
        await viewModel.escalate()
        #expect(viewModel.state.announcement == nil)
    }

    @Test func sendingAReplyClearsTheBoxAndAnnouncesIt() async {
        let viewModel = makeViewModel()
        await viewModel.observeToday()
        viewModel.select(itemID: "a")
        viewModel.updateReply("Thanks")
        await viewModel.sendReply()
        #expect(viewModel.state.reply.isEmpty && viewModel.state.replyFailure == nil)
        #expect(viewModel.state.isReplying == false)
        #expect(viewModel.state.announcement?.kind == .replySent)
    }

    @Test func aFailedReplyKeepsTheTextSoNothingIsLost() async {
        let viewModel = makeViewModel(replyError: .unavailable)
        await viewModel.observeToday()
        viewModel.select(itemID: "a")
        viewModel.updateReply("Thanks")
        await viewModel.sendReply()
        #expect(viewModel.state.reply == "Thanks" && viewModel.state.replyFailure == .unavailable)
    }

    @Test func aMissingItemSaysSoAndSelectingAgainClearsTheReply() async {
        let viewModel = makeViewModel(replyError: .notFound)
        await viewModel.observeToday()
        viewModel.select(itemID: "a")
        viewModel.updateReply("Thanks")
        await viewModel.sendReply()
        #expect(viewModel.state.replyFailure == .gone)
        viewModel.select(itemID: nil)
        viewModel.select(itemID: "a")
        #expect(viewModel.state.reply.isEmpty && viewModel.state.replyFailure == nil)
    }
}
