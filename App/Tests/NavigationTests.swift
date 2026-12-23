import ActionsComponent
import AppKit
import EMCore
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

    private func open(_ row: Int, _ title: String, on screen: HostedScreen) async throws {
        try #require(screen.views(NSTableView.self).first).selectRowIndexes([row], byExtendingSelection: false)
        try await screen.waitUntil("\(title) opens") { screen.title == title }
    }

    /// Opens the form from a panel, checks which area it starts with, and leaves it.
    private func checkForm(on screen: HostedScreen, startsWith area: String) async throws {
        try await screen.press("Add action")
        let form = try await screen.sheet()
        try await form.waitFor("Area: \(area)")
        try await form.press("Cancel")
        try await screen.waitUntilSheetCloses()
    }

    @Test func aManagerCanAddAnActionFromEveryPanel() async throws {
        let sam = try #require(try await model.sessionComponentAssembler.listAccounts().first)
        let root = CompositionRoot(viewer: sam, reportsToName: nil, database: try LocalDatabase())
        let screen = try await signedIn("sam")
        for (row, title, item) in [
            (5, "Delivery", try #require(try await root.deliveryComponentAssembler.loadDelivery().items.first).title),
            (6, "Service", try #require(try await root.serviceComponentAssembler.loadService().tickets.first).title),
            (9, "People", try #require(try await root.peopleComponentAssembler.loadPeople().people.first).name),
            (12, "Risks and decisions", try #require(try await root.risksComponentAssembler.loadRisks().risks.first).title),
        ] {
            try await open(row, title, on: screen)
            try await screen.press(item)
            try await checkForm(on: screen, startsWith: title)
        }
    }

    @Test func anActionAddedFromTodayIsInMyActions() async throws {
        let screen = try await signedIn("sam")
        try await screen.press("Cloud spend spiked on ledger-service")
        try await screen.press("Add action")
        let form = try await screen.sheet()
        try await form.waitFor("Area: Finance")
        try await form.type("Ask Tom to own the ledger spend")
        try await form.press("Add action")
        try await screen.waitUntilSheetCloses()
        try await open(2, "My actions", on: screen)
        try await screen.waitFor("Mark done: Ask Tom to own the ledger spend")
    }

    @Test func theHeadsActionComesFromTheEscalation() async throws {
        let screen = try await signedIn("morgan")
        try await screen.press("Only one person understands the ledger service")
        try await checkForm(on: screen, startsWith: "Escalation")
    }

    @Test func onlyRealAreasAreWhereAnActionComesFrom() {
        #expect(Area.today.actionSource == nil && Area.myActions.actionSource == nil)
        for area in Area.allCases.dropFirst(2) { #expect(area.actionSource != nil, "\(area)") }
        #expect(Area.risks.actionSource == .area(.risks))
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
