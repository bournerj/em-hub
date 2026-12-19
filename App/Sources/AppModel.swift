import Foundation
import LocalStore
import NavigationUI
import Observation
import SessionComponent

/// Which screen the window shows: nothing yet, the sign-in screen, or the app
/// for the account that is signed in.
@MainActor
@Observable
final class AppModel {
    enum State {
        case starting
        case signedOut
        case signedIn(CompositionRoot)
    }

    private(set) var state: State = .starting
    /// The sign-in screen is showing straight after a reset.
    private(set) var didReset = false

    let navigationUIAssembler = NavigationUIAssembler()
    private(set) var sessionComponentAssembler: SessionComponentAssembler
    private var database: LocalDatabase

    init() {
        let database = Self.openDatabase()
        self.database = database
        sessionComponentAssembler = SessionComponentAssembler(source: .local(database))
    }

    /// UI tests ask for a database that is forgotten at quit, so they start from
    /// the same seed every time and never touch real test data.
    private static var usesFile: Bool {
        #if DEBUG
        ProcessInfo.processInfo.environment["EMHUB_DATABASE"] != "memory"
        #else
        true
        #endif
    }

    /// If the file can't be opened the app still runs, on a database that is
    /// forgotten at quit, so a problem with the disk doesn't stop it starting.
    private static func openDatabase() -> LocalDatabase {
        (usesFile ? LocalDatabase.defaultURL.flatMap { try? LocalDatabase(url: $0) } : nil) ?? (try! LocalDatabase())
    }

    /// Throws away every test account's data and starts again from the seed.
    /// The app goes back to the sign-in screen, built from scratch so nothing
    /// from the old database is left in any view.
    func resetTestData() async {
        state = .starting
        didReset = true
        // Let go of the old database, which closes it, before its file is deleted.
        let placeholder = try! LocalDatabase()
        database = placeholder
        sessionComponentAssembler = SessionComponentAssembler(source: .local(placeholder))
        if Self.usesFile, let url = LocalDatabase.defaultURL { try? LocalDatabase.deleteFiles(at: url) }
        database = Self.openDatabase()
        sessionComponentAssembler = SessionComponentAssembler(source: .local(database))
        state = .signedOut
    }

    /// Goes straight in as the account that was signed in last time, if any.
    func start() async {
        guard case .starting = state else { return }
        if let viewer = try? await sessionComponentAssembler.getViewer() {
            await enter(as: viewer)
        } else {
            state = .signedOut
        }
    }

    func signedIn(_ viewer: Viewer) async {
        await enter(as: viewer)
    }

    /// Signs out so someone else can sign in. The next launch asks who is using the app.
    func switchAccount() async {
        try? await sessionComponentAssembler.signOut()
        state = .signedOut
    }

    private func enter(as viewer: Viewer) async {
        let accounts = (try? await sessionComponentAssembler.listAccounts()) ?? []
        let reportsToName = accounts.first { $0.id == viewer.reportsTo }?.name
        state = .signedIn(CompositionRoot(viewer: viewer, reportsToName: reportsToName, database: database))
    }
}
