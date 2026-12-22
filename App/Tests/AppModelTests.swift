import Foundation
import LocalStore
import SessionComponent
import Testing
import TodayComponent

/// Starting up, signing in and out, and resetting. Each test has its own
/// database file, never the app's.
@MainActor
final class AppModelTests {
    private let folder = FileManager.default.temporaryDirectory.appending(path: "em-hub-\(UUID().uuidString)", directoryHint: .isDirectory)
    private var file: URL { folder.appending(path: "db.sqlite") }

    deinit { try? FileManager.default.removeItem(at: folder) }

    private func viewer(_ model: AppModel) -> Viewer? {
        if case .signedIn(let root) = model.state { root.viewer } else { nil }
    }

    private func isSignedOut(_ model: AppModel) -> Bool {
        if case .signedOut = model.state { true } else { false }
    }

    @Test func theFirstLaunchAsksWhoIsUsingTheApp() async {
        let model = AppModel(databaseURL: file)
        #expect(viewer(model) == nil && !isSignedOut(model))
        await model.start()
        #expect(isSignedOut(model) && !model.didReset)
    }

    @Test func theNextLaunchGoesStraightIn() async throws {
        let first = AppModel(databaseURL: file)
        let sam = try await first.sessionComponentAssembler.signIn(accountID: "sam")
        await first.signedIn(sam)
        #expect(viewer(first) == sam)

        let second = AppModel(databaseURL: file)
        await second.start()
        #expect(viewer(second) == sam)
    }

    @Test func startingAgainDoesNotDisturbWhoIsSignedIn() async throws {
        let model = AppModel(databaseURL: nil)
        await model.start()
        let sam = try await model.sessionComponentAssembler.listAccounts()[0]
        await model.signedIn(sam)
        await model.start()
        #expect(viewer(model) == sam)
    }

    @Test func switchingAccountIsRememberedAtTheNextLaunch() async throws {
        let model = AppModel(databaseURL: file)
        await model.signedIn(try await model.sessionComponentAssembler.signIn(accountID: "morgan"))
        await model.switchAccount()
        #expect(isSignedOut(model))
        let next = AppModel(databaseURL: file)
        await next.start()
        #expect(isSignedOut(next))
    }

    @Test func resettingPutsBackTheSeed() async throws {
        let model = AppModel(databaseURL: file)
        await model.signedIn(try await model.sessionComponentAssembler.signIn(accountID: "sam"))
        if case .signedIn(let root) = model.state {
            let actions = root.actionsComponentAssembler
            try await actions.completeAction(id: try #require(try await actions.loadActions().actions.first).id)
        }
        await model.resetTestData()
        #expect(isSignedOut(model) && model.didReset)
        #expect(try await model.sessionComponentAssembler.getViewer() == nil)
        await model.signedIn(try await model.sessionComponentAssembler.signIn(accountID: "sam"))
        guard case .signedIn(let root) = model.state else { Issue.record("Not signed in"); return }
        #expect(try await root.actionsComponentAssembler.loadActions().actions.count == 5)
    }

    @Test func aFileThatCannotBeOpenedDoesNotStopTheApp() async throws {
        let model = AppModel(databaseURL: URL(filePath: "/dev/null/em-hub/db.sqlite"))
        await model.start()
        #expect(isSignedOut(model))
        #expect(try await !model.sessionComponentAssembler.listAccounts().isEmpty)
    }

    @Test func onlyUITestsGetADatabaseThatIsForgotten() {
        #expect(AppModel.databaseURL(environment: ["EMHUB_DATABASE": "memory"]) == nil)
        #expect(AppModel.databaseURL(environment: [:])?.lastPathComponent == "emhub.sqlite")
        #expect(AppModel.databaseURL(environment: ["EMHUB_DATABASE": "other"])?.lastPathComponent == "emhub.sqlite")
    }

    /// The manager's name is only for showing who has an escalation.
    @Test func losingTheAccountListDoesNotStopSomeoneSigningIn() async throws {
        let model = AppModel(databaseURL: file)
        let sam = try await model.sessionComponentAssembler.signIn(accountID: "sam")
        try await LocalDatabase(url: file).execute("DROP TABLE accounts")
        await model.signedIn(sam)
        #expect(viewer(model) == sam)
    }

    @Test func anEscalationNamesThePersonTheManagerReportsTo() async throws {
        let model = AppModel(databaseURL: file)
        await model.signedIn(try await model.sessionComponentAssembler.signIn(accountID: "sam"))
        guard case .signedIn(let root) = model.state else { Issue.record("Not signed in"); return }
        let today = root.todayComponentAssembler
        for await state in today.observeToday() {
            guard case .loaded(let snapshot) = state else { continue }
            try await today.escalateItem(itemID: try #require(snapshot.items.first { $0.level != .escalated }).id, note: "Please help")
            break
        }
        let names = try await LocalDatabase(url: file).query("SELECT to_name FROM escalations").compactMap { $0.text("to_name") }
        #expect(!names.isEmpty && Set(names) == ["Morgan Ellis"])
    }
}
