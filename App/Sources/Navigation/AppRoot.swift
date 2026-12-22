import SwiftUI

/// What the window shows: the sign-in screen, or the app for whoever is signed in.
struct AppRoot: View {
    let model: AppModel

    var body: some View {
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
}
