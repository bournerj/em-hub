import Foundation
import Testing
import TodayComponent

@testable import TodayUI

private struct StubLoadRollup: LoadTodayRollup {
    var result: Result<TodayRollup, TodayRollupError>

    func callAsFunction() async throws(TodayRollupError) -> TodayRollup { try result.get() }
}

private nonisolated let escalation = HeadItem(
    id: "e", level: .escalated, title: "Ledger", teams: ["Payments"], detail: "Help", escalatedBy: "Sam Okafor",
    waiting: .seconds(86400), thread: [ThreadMessage(id: "m1", author: .manager("Sam Okafor"), text: "Help", date: .now)]
)
private nonisolated let rollup = TodayRollup(date: .now, items: [escalation], teams: [])

private struct StubAcknowledge: AcknowledgeHeadItem {
    var fails: HeadItemActionError?

    func callAsFunction(itemID: String) async throws(HeadItemActionError) -> HeadItem {
        if let fails { throw fails }
        return HeadItem(
            id: escalation.id, level: .escalated, title: escalation.title, teams: escalation.teams, detail: "Help",
            escalatedBy: "Sam Okafor", waiting: escalation.waiting, thread: escalation.thread, isAcknowledged: true
        )
    }
}

private struct StubReply: ReplyToHeadItem {
    var fails: HeadItemActionError?

    func callAsFunction(itemID: String, text: String) async throws(HeadItemActionError) -> HeadItem {
        if let fails { throw fails }
        return HeadItem(
            id: escalation.id, level: .escalated, title: escalation.title, teams: escalation.teams, detail: "Help",
            escalatedBy: "Sam Okafor", waiting: escalation.waiting,
            thread: escalation.thread + [ThreadMessage(id: "m2", author: .headOfEngineering, text: text, date: .now)], isAcknowledged: true
        )
    }
}

@MainActor
private func makeViewModel(
    result: Result<TodayRollup, TodayRollupError> = .success(rollup),
    acknowledge: HeadItemActionError? = nil, reply: HeadItemActionError? = nil
) -> RealTodayRollupViewModel {
    RealTodayRollupViewModel(
        loadTodayRollup: StubLoadRollup(result: result),
        acknowledgeHeadItem: StubAcknowledge(fails: acknowledge),
        replyToHeadItem: StubReply(fails: reply)
    )
}

@MainActor
struct TodayRollupViewModelTests {
    @Test func startsLoadingThenShowsTheRollup() async {
        let viewModel = makeViewModel()
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(rollup))
    }

    @Test func showsAFailure() async {
        let viewModel = makeViewModel(result: .failure(.unavailable))
        await viewModel.load()
        #expect(viewModel.state == .failed)
    }
}

@MainActor
struct HeadItemActionTests {
    @Test func acknowledgingMarksTheItemAndAnnounces() async {
        let viewModel = makeViewModel()
        await viewModel.load()
        viewModel.select(itemID: "e")
        await viewModel.acknowledge()
        #expect(viewModel.selectedItem?.isAcknowledged == true)
        #expect(viewModel.announcement?.kind == .itemAcknowledged)
        #expect(!viewModel.isAcknowledging)
    }

    @Test func replyingAddsToTheThreadClearsTheDraftAndAnnounces() async {
        let viewModel = makeViewModel()
        await viewModel.load()
        viewModel.select(itemID: "e")
        viewModel.updateDraft("Yes, from January.")
        await viewModel.reply()
        #expect(viewModel.selectedItem?.thread.last?.text == "Yes, from January.")
        #expect(viewModel.draft.isEmpty)
        #expect(viewModel.announcement?.kind == .replySent)
    }

    @Test func aFailedReplyKeepsTheDraftSoNothingIsLost() async {
        let viewModel = makeViewModel(reply: .unavailable)
        await viewModel.load()
        viewModel.select(itemID: "e")
        viewModel.updateDraft("Draft")
        await viewModel.reply()
        #expect(viewModel.draft == "Draft")
        #expect(viewModel.actionFailure == .unavailable)
    }

    @Test func aMissingItemSaysSo() async {
        let viewModel = makeViewModel(acknowledge: .notFound)
        await viewModel.load()
        viewModel.select(itemID: "e")
        await viewModel.acknowledge()
        #expect(viewModel.actionFailure == .gone)
    }

    @Test func choosingAnotherItemClearsTheDraftAndFailure() async {
        let viewModel = makeViewModel(reply: .unavailable)
        await viewModel.load()
        viewModel.select(itemID: "e")
        viewModel.updateDraft("Draft")
        await viewModel.reply()
        viewModel.select(itemID: nil)
        #expect(viewModel.draft.isEmpty && viewModel.actionFailure == nil)
    }
}

struct TodayRollupTextTests {
    @Test func itemsReadLikeTheDesign() {
        let escalated = HeadItem(
            id: "e", level: .escalated, title: "t", teams: ["Payments"], detail: "I need help.",
            escalatedBy: "Sam Okafor", waiting: .seconds(2 * 86400)
        )
        #expect(escalated.detailLine == "Payments · Sam Okafor: “I need help.”")
        #expect(escalated.waitingText == "2d")
        let threshold = HeadItem(id: "t", level: .threshold, title: "t", teams: [], detail: "Mostly Mobile", escalatedBy: nil, waiting: .seconds(9 * 3600))
        #expect(threshold.detailLine == "All teams · Mostly Mobile")
    }

    @Test func teamCellsAreWorded() {
        #expect(DeliveryGlance.late("Passkeys", by: .seconds(14 * 86400)).text == "Passkeys 2 weeks late")
        #expect(SpendGlance.over(0.12).text == "12% over")
        #expect(SpendGlance.onBudget.text == "On budget")
        let full = TeamGlance(team: "Data", delivery: .sprintOnTrack, serviceSla: 0.97, securityOverdue: 0, spend: .onBudget, size: 6, openRoles: 0)
        let open = TeamGlance(team: "Identity", delivery: .sprintOnTrack, serviceSla: 0.97, securityOverdue: 0, spend: .onBudget, size: 7, openRoles: 1)
        #expect(full.peopleText == "6, full")
        #expect(open.peopleText == "7, 1 open")
    }
}

struct ThreadTextTests {
    private let fromHead = ThreadMessage(id: "1", author: .headOfEngineering, text: "Ok", date: .now)
    private let fromSam = ThreadMessage(id: "2", author: .manager("Sam Okafor"), text: "Help", date: .now)

    @Test func theHeadOfEngineeringSeesTheirOwnMessagesAsYou() {
        let own = fromHead.designMessage(viewer: .headOfEngineering)
        let other = fromSam.designMessage(viewer: .headOfEngineering)
        #expect(own.author == "You" && own.isOwn)
        #expect(other.author == "Sam Okafor" && !other.isOwn)
    }

    @Test func theManagerSeesTheHeadByRoleAndTheirOwnAsYou() {
        let head = fromHead.designMessage(viewer: .manager)
        let own = fromSam.designMessage(viewer: .manager)
        #expect(head.author == "Head of Engineering" && !head.isOwn)
        #expect(own.author == "You" && own.isOwn)
    }

    @Test func factsListTeamsSenderAndWait() {
        #expect(escalation.facts.count == 3)
        #expect(escalation.acknowledgedText.isEmpty)
    }

    @Test func anAcknowledgedItemSaysSoWhereTheOwnerGoes() {
        var item = AttentionItem(
            id: "x", level: .escalated, area: .people, title: "t", detail: "d", summary: "s", owner: .unassigned,
            waiting: nil, facts: [], response: EscalationResponse(isAcknowledged: true, thread: [])
        )
        #expect(item.ownerText == "Acknowledged")
        item.response = EscalationResponse(isAcknowledged: false, thread: [])
        #expect(item.ownerText == "Unassigned")
    }
}
