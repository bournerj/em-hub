import ActionsComponent
import Foundation
import ScreenTesting
import SwiftUI
import Testing

@testable import ActionsUI

/// Keeps what it was asked to add, and fails or waits when told to.
@MainActor
private final class StubAddAction: AddAction {
    var fails: Bool
    private(set) var added: [NewAction] = []
    private(set) var calls = 0
    private var isHolding = false

    init(fails: Bool = false) { self.fails = fails }

    func hold() { isHolding = true }
    func release() { isHolding = false }

    func callAsFunction(_ action: NewAction) async throws(ActionsError) {
        calls += 1
        while isHolding { await Task.yield() }
        if fails { throw .unavailable }
        added.append(action)
    }
}

/// 17 December 2026, midday.
private nonisolated let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

@MainActor
struct AddActionViewModelTests {
    private let add = StubAddAction()

    private func viewModel(source: ActionSource? = nil, dueInDays: Int = 0) -> RealAddActionViewModel {
        RealAddActionViewModel(request: AddActionRequest(source: source, dueInDays: dueInDays), addAction: add, now: december17)
    }

    @Test func startsWithWhatWasAskedForAndNoErrors() {
        let today = Calendar.current.startOfDay(for: december17)
        let blank = viewModel()
        #expect(blank.source == nil && blank.due == today && blank.earliestDue == today)
        #expect(!blank.isTitleMissing && !blank.isSourceMissing)
        let fromFinance = viewModel(source: .area(.finance), dueInDays: 1)
        #expect(fromFinance.source == .area(.finance))
        #expect(fromFinance.due == Calendar.current.date(byAdding: .day, value: 1, to: today))
    }

    @Test func onlyAnEscalationOffersEscalation() {
        #expect(viewModel().sources == ActionArea.allCases.map { .area($0) })
        #expect(viewModel(source: .area(.finance)).sources.count == 8)
        #expect(viewModel(source: .escalation).sources.last == .escalation)
    }

    @Test func savesWhatWasTyped() async {
        let viewModel = viewModel(source: .area(.people), dueInDays: 1)
        viewModel.title = " Book a 1:1 "
        #expect(await viewModel.save() == "Book a 1:1")
        #expect(add.added == [NewAction(title: "Book a 1:1", source: .area(.people), due: viewModel.due)])
        #expect(!viewModel.isSaving && !viewModel.saveFailed)
        #expect(viewModel.announcement == nil)
    }

    @Test func saysEverythingThatIsMissingAndClearsEachAsItIsPutRight() async {
        let viewModel = viewModel()
        #expect(await viewModel.save() == nil)
        #expect(viewModel.isTitleMissing && viewModel.isSourceMissing)
        #expect(viewModel.announcement?.text == "Say what needs doing. Choose an area.")
        let first = viewModel.announcement?.id
        viewModel.title = "Ask Tom"
        #expect(!viewModel.isTitleMissing && viewModel.isSourceMissing)
        #expect(await viewModel.save() == nil)
        #expect(viewModel.announcement?.text == "Choose an area.")
        #expect(viewModel.announcement?.id != first)
        viewModel.source = .area(.goals)
        #expect(!viewModel.isSourceMissing)
        viewModel.title = " "
        #expect(await viewModel.save() == nil)
        #expect(viewModel.announcement?.text == "Say what needs doing.")
        #expect(add.calls == 0)
    }

    @Test func aFailedSaveKeepsWhatWasTypedAndCanBeTriedAgain() async {
        let viewModel = viewModel(source: .area(.people))
        viewModel.title = "Ask Tom"
        add.fails = true
        #expect(await viewModel.save() == nil)
        #expect(viewModel.saveFailed && !viewModel.isSaving && viewModel.title == "Ask Tom")
        #expect(viewModel.announcement?.text == "Couldn't add the action. Try again.")
        add.fails = false
        #expect(await viewModel.save() == "Ask Tom")
        #expect(!viewModel.saveFailed)
    }

    @Test func savingTwiceAtOnceAddsItOnce() async {
        let viewModel = viewModel(source: .area(.people))
        viewModel.title = "Ask Tom"
        add.hold()
        let first = Task { await viewModel.save() }
        while add.calls == 0 { await Task.yield() }
        #expect(viewModel.isSaving)
        #expect(await viewModel.save() == nil)
        add.release()
        #expect(await first.value == "Ask Tom")
        #expect(add.calls == 1)
    }
}

/// The form as it is drawn, opened from My actions.
@MainActor
struct AddActionScreenTests {
    private let component = ActionsComponentAssembler(source: .sample(delay: .zero), audience: .engineeringManager(team: "Payments"))

    private func myActions() async throws -> HostedScreen {
        let screen = HostedScreen(NavigationStack { ActionsUIAssembler(actionsComponentAssembler: component).makeActionsScreen() })
        try await screen.waitFor(try #require(try await component.loadActions().actions.first).title)
        return screen
    }

    @Test func anActionAddedFromMyActionsShowsInTheList() async throws {
        let screen = try await myActions()
        try await screen.pressToolbar("Add action")
        let sheet = try await screen.sheet()
        try await sheet.type("Ask Tom about the invoice")
        try await sheet.choose("Finance", from: "Area")
        try await sheet.press("Add action")
        try await screen.waitUntilSheetCloses()
        try await screen.waitFor("Mark done: Ask Tom about the invoice")
        let added = try #require(try await component.loadActions().actions.first { $0.title == "Ask Tom about the invoice" })
        #expect(added.source == .area(.finance) && added.isDueToday)
    }

    @Test func theFormSaysWhatIsMissingAndCancelAddsNothing() async throws {
        let before = try await component.loadActions().actions.count
        let screen = try await myActions()
        try await screen.pressToolbar("Add action")
        let sheet = try await screen.sheet()
        #expect(!sheet.spoken.contains("Say what needs doing."))
        try await sheet.press("Add action")
        try await sheet.waitFor("Say what needs doing.", "Choose an area.")
        try await sheet.press("Cancel")
        try await screen.waitUntilSheetCloses()
        #expect(try await component.loadActions().actions.count == before)
    }

    @Test func returnAddsAndEscCancels() async throws {
        let add = StubAddAction()
        let viewModel = RealAddActionViewModel(request: AddActionRequest(source: nil, dueInDays: 0), addAction: add)
        var added: [String] = [], cancels = 0
        let sheet = HostedScreen(AddActionSheet(viewModel: viewModel, onAdded: { added.append($0) }, onCancel: { cancels += 1 }))
        sheet.pressKey("\r", code: 36)
        try await sheet.waitFor("Say what needs doing.")
        // The first thing to put right is ready to type into.
        try await sheet.waitUntil("the action has the keyboard") { sheet.window.firstResponder is NSTextView }
        try await sheet.type("Ask Tom")
        try await sheet.waitUntilGone("Say what needs doing.")
        viewModel.source = .area(.goals)
        try await sheet.waitUntilGone("Choose an area.")
        sheet.pressKey("\r", code: 36)
        try await sheet.waitUntil("it is added") { added == ["Ask Tom"] }
        #expect(add.calls == 1 && cancels == 0)
        sheet.pressKey("\u{1b}", code: 53)
        try await sheet.waitUntil("it is cancelled") { cancels == 1 }
    }

    @Test func nothingCanBeChangedWhileItSaves() async throws {
        let add = StubAddAction()
        let sheet = HostedScreen(AddActionSheet(
            viewModel: RealAddActionViewModel(request: AddActionRequest(source: .area(.goals), dueInDays: 0), addAction: add),
            onAdded: { _ in }, onCancel: {}
        ))
        try await sheet.type("Ask Tom")
        add.hold()
        try await sheet.press("Add action")
        try await sheet.waitUntil("it is saving") { try !sheet.control("Cancel").isEnabled }
        #expect(try !sheet.control("Area").isEnabled)
        add.release()
        try await sheet.waitUntil("it has saved") { try sheet.control("Cancel").isEnabled }
    }

    @Test func aFormThatCannotSaveStaysOpenAndSaysSo() async throws {
        let sheet = HostedScreen(AddActionSheet(
            viewModel: RealAddActionViewModel(
                request: AddActionRequest(source: .area(.people), dueInDays: 1), addAction: StubAddAction(fails: true)
            ),
            onAdded: { _ in Issue.record("It wasn't added") }, onCancel: {}
        ))
        try await sheet.type("Ask Tom")
        try await sheet.press("Add action")
        try await sheet.waitFor("Couldn't add the action. Try again.")
    }

    @Test func onlyTheAreaIsAskedForWhenTheActionIsTyped() async throws {
        let add = StubAddAction()
        let sheet = HostedScreen(AddActionSheet(
            viewModel: RealAddActionViewModel(request: AddActionRequest(source: nil, dueInDays: 0), addAction: add),
            onAdded: { _ in Issue.record("It wasn't added") }, onCancel: {}
        ))
        try await sheet.type("Ask Tom")
        try await sheet.press("Add action")
        try await sheet.waitFor("Choose an area.")
        #expect(!sheet.spoken.contains("Say what needs doing."))
        #expect(add.calls == 0)
    }

    @Test func anotherScreenCanOpenTheFormAndItClosesOnceAdded() async throws {
        let shown = ShownRequest()
        let screen = HostedScreen(OtherScreen(shown: shown, assembler: ActionsUIAssembler(actionsComponentAssembler: component)))
        shown.request = AddActionRequest(source: .area(.service), dueInDays: 1)
        let sheet = try await screen.sheet()
        try await sheet.type("Call the merchant")
        try await sheet.press("Add action")
        try await screen.waitUntilSheetCloses()
        #expect(shown.request == nil)
        let added = try #require(try await component.loadActions().actions.first { $0.title == "Call the merchant" })
        #expect(added.source == .area(.service) && !added.isDueToday)
    }
}

/// The request another screen would hold.
@MainActor @Observable
private final class ShownRequest {
    var request: AddActionRequest?
}

private struct OtherScreen: View {
    @Bindable var shown: ShownRequest
    let assembler: ActionsUIAssembler

    var body: some View {
        Text(verbatim: "Another screen").modifier(assembler.makeAddActionPresenter(request: $shown.request))
    }
}
