import SecurityComponent
import SwiftUI

/// Builds the Security screen with its real dependencies. The app's navigation
/// calls this without needing to know about view models or use cases.
public struct SecurityUIAssembler {
    private let securityComponentAssembler: SecurityComponentAssembler

    public init(securityComponentAssembler: SecurityComponentAssembler) {
        self.securityComponentAssembler = securityComponentAssembler
    }

    /// The Head of Engineering's view: security across teams.
    public func makeSecurityRollupScreen() -> some View {
        SecurityRollupRoot(loadSecurityRollup: securityComponentAssembler.loadSecurityRollup)
    }

    public func makeSecurityScreen() -> some View {
        SecurityRoot(loadSecurity: securityComponentAssembler.loadSecurity)
    }
}

/// Keeps the view model alive while the app re-draws around the screen.
private struct SecurityRoot: View {
    @State private var viewModel: RealSecurityViewModel

    init(loadSecurity: any LoadSecurity) {
        _viewModel = State(initialValue: RealSecurityViewModel(loadSecurity: loadSecurity))
    }

    var body: some View {
        SecurityScreen(viewModel: viewModel)
    }
}

private struct SecurityRollupRoot: View {
    @State private var viewModel: RealSecurityRollupViewModel

    init(loadSecurityRollup: any LoadSecurityRollup) {
        _viewModel = State(initialValue: RealSecurityRollupViewModel(loadSecurityRollup: loadSecurityRollup))
    }

    var body: some View {
        SecurityRollupScreen(viewModel: viewModel)
    }
}
