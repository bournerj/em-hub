import AppKit
import EMCore
import LocalStore
import ScreenTesting
import SessionComponent
import SwiftUI
import Testing

@testable import NavigationUI

private struct Flaky: ListAccounts {
    let real: any ListAccounts
    let first = FailOnce()

    func callAsFunction() async throws(SessionError) -> [Viewer] {
        if first.shouldFail() { throw .unavailable }
        return try await real()
    }
}

private struct Refuses: SignIn {
    func callAsFunction(accountID: String) async throws(SessionError) -> Viewer { throw .unavailable }
}

private struct NeverAnswers: SignIn {
    func callAsFunction(accountID: String) async throws(SessionError) -> Viewer {
        try? await Task.sleep(for: .seconds(60))
        throw .unavailable
    }
}

@Observable
private final class Chosen {
    var area: Area? = .today
    var signedIn: [String] = []
    var resets = 0
    var switches = 0
}

/// The sign-in screen and the sidebar as they are drawn.
@MainActor
struct NavigationScreenTests {
    private let session: SessionComponentAssembler
    private let chosen = Chosen()

    init() throws { session = SessionComponentAssembler(source: .local(try LocalDatabase())) }

    private func signInScreen(
        listAccounts: (any ListAccounts)? = nil, signIn: (any SignIn)? = nil, didReset: Bool = false
    ) -> HostedScreen {
        HostedScreen(NavigationStack {
            NavigationUIAssembler().makeSignInScreen(
                listAccounts: listAccounts ?? session.listAccounts, signIn: signIn ?? session.signIn, didReset: didReset,
                onSignedIn: { [chosen] in chosen.signedIn.append($0.id) }, onResetTestData: { [chosen] in chosen.resets += 1 }
            )
        })
    }

    @Test func listsEveryAccountAndSignsInAsTheOneChosen() async throws {
        let accounts = try await session.listAccounts()
        let screen = signInScreen()
        try await screen.waitFor(try #require(accounts.first).name)
        for account in accounts { #expect(screen.spoken.contains("\(account.name): \(account.summary)")) }
        try await screen.press("Ines Rao")
        try await screen.waitUntil("the app hears about it") { chosen.signedIn == ["ines"] }
    }

    @Test func signingInIsReadAloudWithTheName() {
        #expect(String(localized: NavigationStrings.signInAnnouncement("Ines Rao")).contains("Ines Rao"))
    }

    @Test func aFailedListCanBeTriedAgain() async throws {
        let screen = signInScreen(listAccounts: Flaky(real: session.listAccounts), didReset: true)
        try await screen.press("Try again")
        try await screen.waitFor("Sam Okafor")
    }

    @Test func aFailedSignInSaysSo() async throws {
        let screen = signInScreen(signIn: Refuses())
        try await screen.press("Sam Okafor")
        try await screen.waitFor(String(localized: NavigationStrings.signInError))
        #expect(chosen.signedIn.isEmpty)
    }

    @Test func resettingAsksFirst() async throws {
        let screen = signInScreen()
        try await screen.press(String(localized: NavigationStrings.resetButton))
        try await screen.waitUntil("it asks") { screen.window.attachedSheet != nil }
        #expect(chosen.resets == 0)
        let sheet = try #require(screen.window.attachedSheet)
        let confirm = try #require(HostedScreen.buttons(in: sheet).first { $0.title == String(localized: NavigationStrings.resetConfirm) })
        confirm.performClick(nil)
        try await screen.waitUntil("the app hears about it") { chosen.resets == 1 }
    }

    @Test(arguments: [("sam", "Payments"), ("morgan", "4")])
    func theSidebarListsEveryAreaAndWhoIsSignedIn(id: String, detail: String) async throws {
        let viewer = try await session.signIn(accountID: id)
        let screen = HostedScreen(NavigationSplitView {
            NavigationUIAssembler().makeSidebar(
                selection: Binding(get: { chosen.area }, set: { chosen.area = $0 }), viewer: viewer, todayCount: 7,
                onSwitchAccount: { chosen.switches += 1 }
            )
        } detail: { EmptyView() })
        try await screen.waitFor(viewer.name, detail)
        for area in Area.allCases { #expect(screen.spoken.contains(String(localized: area.title))) }
        #expect(screen.spoken.contains("7"))
        #expect(viewer.summary.contains(detail))

        // Row 0 is the first section's empty heading and row 1 is Today.
        let list = try #require(screen.views(NSTableView.self).first)
        list.selectRowIndexes([2], byExtendingSelection: false)
        try await screen.waitUntil("the app hears about it") { chosen.area == .myActions }

        try await screen.press(String(localized: NavigationStrings.switchAccount))
        #expect(chosen.switches == 1)
    }

    @Test func onlyTodayHasACount() async throws {
        let viewer = try await session.signIn(accountID: "sam")
        let screen = HostedScreen(NavigationSplitView {
            NavigationUIAssembler().makeSidebar(
                selection: .constant(.today), viewer: viewer, todayCount: 7, onSwitchAccount: {}
            )
        } detail: { EmptyView() })
        try await screen.waitFor("7")
        let lines = screen.spoken.components(separatedBy: "\n")
        #expect(lines.filter { $0.contains("7") }.count == 1, "\(lines)")
        let count = try #require(lines.firstIndex { $0.contains("7") })
        let next = try #require(lines.firstIndex { $0.contains(String(localized: Area.myActions.title)) })
        #expect(count < next)
    }

    @Test func onlyTheAccountSigningInShowsASpinner() async throws {
        let screen = signInScreen(signIn: NeverAnswers())
        try await screen.waitFor("Sam Okafor")
        #expect(screen.views(NSProgressIndicator.self).isEmpty)
        try await screen.press("Ines Rao")
        try await screen.waitUntil("it is signing in") { !screen.views(NSProgressIndicator.self).isEmpty }
        #expect(screen.views(NSProgressIndicator.self).count == 1)
    }
}
