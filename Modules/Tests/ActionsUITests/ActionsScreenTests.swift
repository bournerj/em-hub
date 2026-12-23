import EMCore
import ActionsComponent
import ScreenTesting
import SwiftUI
import Testing

@testable import ActionsUI

private struct Flaky: LoadActions {
    let real = ActionsComponentAssembler(source: .sample(delay: .zero), audience: .headOfEngineering)
    let first = FailOnce()

    func callAsFunction() async throws(ActionsError) -> ActionsOverview {
        if first.shouldFail() { throw .unavailable }
        return try await real.loadActions()
    }
}

private struct Refuses: CompleteAction, ReopenAction, AddAction {
    func callAsFunction(_ action: NewAction) async throws(ActionsError) { throw .unavailable }
    func callAsFunction(id: String) async throws(ActionsError) { throw .unavailable }
}

/// The screen as it is drawn, with the component's own made-up data.
@MainActor
struct ActionsScreenTests {
    private let component = ActionsComponentAssembler(source: .sample(delay: .zero), audience: .engineeringManager(team: "Payments"))

    @Test func anActionCanBeMarkedDoneAndReopened() async throws {
        let actions = try await component.loadActions().actions
        let action = try #require(actions.first)
        let screen = HostedScreen(NavigationStack { ActionsUIAssembler(actionsComponentAssembler: component).makeActionsScreen() })
        try await screen.waitFor(action.completeLabel)
        for action in actions { #expect(screen.spoken.contains(action.title)) }

        try await screen.press(action.completeLabel)
        try await screen.waitFor("Reopen: \(action.title)")
        #expect(try await component.loadActions().done.map(\.id) == [action.id])

        try await screen.press("Reopen: \(action.title)")
        try await screen.waitFor(action.completeLabel)
        #expect(try await component.loadActions().done.isEmpty)
    }

    @Test func theHeadOfEngineeringSeesATable() async throws {
        let head = ActionsComponentAssembler(source: .sample(delay: .zero), audience: .headOfEngineering)
        let actions = try await head.loadActions().actions
        let screen = HostedScreen(NavigationStack { ActionsUIAssembler(actionsComponentAssembler: head).makeActionsScreen() })
        try await screen.waitFor(try #require(actions.first).title)
        for action in actions { #expect(screen.spoken.contains(action.dueText)) }
        #expect(screen.subtitle == String(localized: ActionsStrings.subtitleHead))
    }

    @Test func anEmptyListSaysSo() async throws {
        let nobody = ActionsComponentAssembler(source: .sample(delay: .zero), audience: .engineeringManager(team: "Nobody"))
        let screen = HostedScreen(NavigationStack { ActionsUIAssembler(actionsComponentAssembler: nobody).makeActionsScreen() })
        try await screen.waitFor(String(localized: ActionsStrings.noActions))
    }

    @Test func changesThatFailSaySo() async throws {
        let actions = try await component.loadActions().actions
        let done = try #require(actions.last)
        let open = try #require(actions.first)
        try await component.completeAction(id: done.id)
        let screen = HostedScreen(NavigationStack {
            ActionsScreen(viewModel: RealActionsViewModel(
                loadActions: component.loadActions, completeAction: Refuses(), reopenAction: Refuses()
            ), addAction: Refuses())
        })
        try await screen.press(open.completeLabel)
        try await screen.waitFor(String(localized: ActionsStrings.completeFailed(open.title)))
        try await screen.press("Reopen: \(done.title)")
        try await screen.waitFor(String(localized: ActionsStrings.reopenFailed(done.title)))
    }

    @Test func tryAgainLoadsTheActions() async throws {
        let screen = HostedScreen(NavigationStack {
            ActionsScreen(viewModel: RealActionsViewModel(loadActions: Flaky(), completeAction: Refuses(), reopenAction: Refuses()), addAction: Refuses())
        })
        try await screen.press("Try again")
        try await screen.waitFor(String(localized: ActionsStrings.sectionOpen))
    }

    @Test func theHeadsTableSaysWhichActionsAreUrgent() async throws {
        let head = ActionsComponentAssembler(source: .sample(delay: .zero), audience: .headOfEngineering)
        let actions = try await head.loadActions().actions
        #expect(Set(actions.map(\.tone)).count > 1)
        let screen = HostedScreen(NavigationStack { ActionsUIAssembler(actionsComponentAssembler: head).makeActionsScreen() })
        try await screen.waitFor(try #require(actions.first).title)
        for action in actions {
            #expect(try screen.row(action.title, columns: 3).last == HostedScreen.status(action.dueText, action.tone))
        }
    }
}
