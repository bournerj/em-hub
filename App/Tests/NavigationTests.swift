import AppKit
import LocalStore
import ScreenTesting
import SessionComponent
import SwiftUI
import Testing

/// The window as it is drawn: signing in, moving between areas, and signing out.
@MainActor
struct NavigationTests {
    private let model = AppModel(databaseURL: nil)

    private func signedIn(_ id: String) async throws -> HostedScreen {
        await model.signedIn(try await model.sessionComponentAssembler.signIn(accountID: id))
        let screen = HostedScreen(AppRoot(model: model))
        try await screen.waitUntil("Today is showing") { screen.title == "Today" }
        return screen
    }

    /// Chooses each row of the sidebar in turn and returns the title it leads to.
    private func visitEveryArea(_ screen: HostedScreen, _ look: (String) async throws -> Void) async throws -> [String] {
        let list = try #require(screen.views(NSTableView.self).first)
        // Rows 0, 3 and 10 are the headings of the sidebar's three sections.
        #expect(list.numberOfRows == 13)
        var titles: [String] = []
        for row in [1, 2, 4, 5, 6, 7, 8, 9, 11, 12] {
            let last = titles.last
            list.selectRowIndexes([row], byExtendingSelection: false)
            try await screen.waitUntil("row \(row) opens") { screen.title != last }
            titles.append(screen.title)
            try await look(screen.title)
        }
        return titles
    }

    @Test(arguments: ["sam", "morgan"])
    func everyRowOfTheSidebarOpensItsOwnScreen(id: String) async throws {
        let names = try await model.sessionComponentAssembler.listAccounts()
        let sam = try #require(names.first)
        let root = CompositionRoot(viewer: sam, reportsToName: nil, database: try LocalDatabase())
        let person = try #require(try await root.peopleComponentAssembler.loadPeople().people.first).name
        let screen = try await signedIn(id)
        let titles = try await visitEveryArea(screen) { title in
            guard title == "People" else { return }
            // Only a manager sees names; the Head of Engineering sees teams.
            try await screen.waitFor(id == "sam" ? person : "Payments")
            #expect(screen.spoken.contains(person) == (id == "sam"))
        }
        #expect(titles.count == 10 && Set(titles).count == 10, "\(titles)")
    }

    @Test func losingTheSelectionKeepsTheScreen() async throws {
        let screen = try await signedIn("sam")
        let list = try #require(screen.views(NSTableView.self).first)
        list.selectRowIndexes([2], byExtendingSelection: false)
        try await screen.waitUntil("My actions opens") { screen.title != "Today" }
        let title = screen.title
        list.deselectAll(nil)
        try await Task.sleep(for: .milliseconds(200))
        #expect(screen.title == title)
    }

    @Test func signingInAndSwitchingAccount() async throws {
        let screen = HostedScreen(AppRoot(model: model))
        try await screen.press("Sam Okafor")
        try await screen.waitUntil("Today is showing") { screen.title == "Today" }
        try await screen.press("Switch account")
        try await screen.waitFor("Morgan Ellis")
        #expect(try await model.sessionComponentAssembler.getViewer() == nil)
    }

    @Test func resettingComesBackToSignIn() async throws {
        let screen = HostedScreen(AppRoot(model: model))
        try await screen.waitFor("Sam Okafor")
        try await screen.press("Reset test data")
        try await screen.waitUntil("it asks") { screen.window.attachedSheet != nil }
        let sheet = try #require(screen.window.attachedSheet)
        try #require(HostedScreen.buttons(in: sheet).first { $0.hasDestructiveAction }).performClick(nil)
        try await screen.waitUntil("it has been reset") { model.didReset }
        try await screen.waitFor("Sam Okafor")
    }
}
