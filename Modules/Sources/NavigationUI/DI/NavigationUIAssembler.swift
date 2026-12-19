import EMCore
import SessionComponent
import SwiftUI

/// Builds the sidebar and the stand-in screens. The app's navigation calls
/// these and decides what each area shows.
public struct NavigationUIAssembler {
    public init() {}

    /// - Parameters:
    ///   - selection: The area the user has chosen. The sidebar changes it.
    ///   - todayCount: How many items are waiting on Today, shown beside it.
    ///   - onSwitchAccount: Called when the user asks to sign in as someone else.
    public func makeSidebar(
        selection: Binding<Area?>, viewer: Viewer, todayCount: Int, onSwitchAccount: @escaping () -> Void
    ) -> some View {
        SidebarScreen(selection: selection, viewer: viewer, todayCount: todayCount, onSwitchAccount: onSwitchAccount)
    }

    /// The screen that asks who is using the app.
    /// - Parameters:
    ///   - didReset: The screen is shown straight after the test data was reset.
    ///   - onSignedIn: Called with the account once it has signed in.
    ///   - onResetTestData: Called when the user confirms erasing the test data.
    public func makeSignInScreen(
        listAccounts: any ListAccounts,
        signIn: any SignIn,
        didReset: Bool,
        onSignedIn: @escaping @MainActor (Viewer) -> Void,
        onResetTestData: @escaping @MainActor () async -> Void
    ) -> some View {
        SignInRoot(
            listAccounts: listAccounts, signIn: signIn, didReset: didReset,
            onSignedIn: onSignedIn, onResetTestData: onResetTestData
        )
    }

    /// For an area that has a design but is not built yet.
    public func makeAreaPlaceholder(area: Area) -> some View {
        AreaPlaceholderScreen(area: area)
    }
}

/// Keeps the view model alive while the app re-draws around the screen.
private struct SignInRoot: View {
    @State private var viewModel: RealSignInViewModel

    init(
        listAccounts: any ListAccounts, signIn: any SignIn, didReset: Bool,
        onSignedIn: @escaping @MainActor (Viewer) -> Void, onResetTestData: @escaping @MainActor () async -> Void
    ) {
        _viewModel = State(initialValue: RealSignInViewModel(
            listAccounts: listAccounts, signIn: signIn, didReset: didReset,
            onSignedIn: onSignedIn, onResetTestData: onResetTestData
        ))
    }

    var body: some View {
        SignInScreen(viewModel: viewModel)
    }
}
