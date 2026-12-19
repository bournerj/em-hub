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

    let navigationUIAssembler = NavigationUIAssembler()
    let sessionComponentAssembler: SessionComponentAssembler
    private let database: LocalDatabase

    init() {
        // If the file can't be opened the app still runs, on a database that is
        // forgotten at quit, so a problem with the disk doesn't stop it starting.
        #if DEBUG
        // UI tests ask for a database that is forgotten at quit, so they start
        // from the same seed every time and never touch real test data.
        let inMemory = ProcessInfo.processInfo.environment["EMHUB_DATABASE"] == "memory"
        #else
        let inMemory = false
        #endif
        database = (inMemory ? nil : LocalDatabase.defaultURL.flatMap { try? LocalDatabase(url: $0) }) ?? (try! LocalDatabase())
        sessionComponentAssembler = SessionComponentAssembler(source: .local(database))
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
