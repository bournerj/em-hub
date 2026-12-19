import SwiftUI

@main
struct EMHubApp: App {
    /// Built once for the app's lifetime.
    @State private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            Group {
                switch model.state {
                case .starting:
                    EmptyView()
                case .signedOut:
                    NavigationStack {
                        model.navigationUIAssembler.makeSignInScreen(
                            listAccounts: model.sessionComponentAssembler.listAccounts,
                            signIn: model.sessionComponentAssembler.signIn,
                            didReset: model.didReset,
                            onSignedIn: { viewer in Task { await model.signedIn(viewer) } },
                            onResetTestData: { await model.resetTestData() }
                        )
                    }
                case .signedIn(let compositionRoot):
                    RootNavigation(compositionRoot: compositionRoot) {
                        Task { await model.switchAccount() }
                    }
                    // A new account gets new screens, so nothing is left over from the last.
                    .id(compositionRoot.viewer.id)
                }
            }
            .task { await model.start() }
        }
        .defaultSize(width: 1440, height: 900)
        .windowResizability(.contentMinSize)
    }
}
