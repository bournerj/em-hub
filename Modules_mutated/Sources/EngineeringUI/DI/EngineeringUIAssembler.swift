import EngineeringComponent
import SwiftUI

/// Builds the Engineering screens with their real dependencies. The app's
/// navigation calls this without needing to know about view models or use cases.
public struct EngineeringUIAssembler {
    private let engineeringComponentAssembler: EngineeringComponentAssembler

    public init(engineeringComponentAssembler: EngineeringComponentAssembler) {
        self.engineeringComponentAssembler = engineeringComponentAssembler
    }

    /// The Head of Engineering's view: engineering across teams.
    public func makeEngineeringRollupScreen() -> some View {
        EngineeringRollupRoot(loadEngineeringRollup: engineeringComponentAssembler.loadEngineeringRollup)
    }

    /// The Engineering overview. Choosing a repository opens its detail inside
    /// this screen, with a back button.
    public func makeEngineeringScreen() -> some View {
        EngineeringRoot(engineeringComponentAssembler: engineeringComponentAssembler)
    }
}

/// Keeps the view model and the navigation path alive while the app re-draws
/// around the screen.
private struct EngineeringRoot: View {
    let engineeringComponentAssembler: EngineeringComponentAssembler
    @State private var viewModel: RealEngineeringViewModel
    @State private var path: [RepositoryRoute] = []

    init(engineeringComponentAssembler: EngineeringComponentAssembler) {
        self.engineeringComponentAssembler = engineeringComponentAssembler
        _viewModel = State(initialValue: RealEngineeringViewModel(loadEngineering: engineeringComponentAssembler.loadEngineering))
    }

    var body: some View {
        NavigationStack(path: $path) {
            EngineeringScreen(viewModel: viewModel) { path.append($0) }
                .navigationDestination(for: RepositoryRoute.self) { route in
                    RepositoryRoot(route: route, loadRepository: engineeringComponentAssembler.loadRepository)
                }
        }
    }
}

private struct RepositoryRoot: View {
    let route: RepositoryRoute
    @State private var viewModel: RealRepositoryViewModel

    init(route: RepositoryRoute, loadRepository: any LoadRepository) {
        self.route = route
        _viewModel = State(initialValue: RealRepositoryViewModel(id: route.id, loadRepository: loadRepository))
    }

    var body: some View {
        RepositoryScreen(viewModel: viewModel, route: route)
    }
}

private struct EngineeringRollupRoot: View {
    @State private var viewModel: RealEngineeringRollupViewModel

    init(loadEngineeringRollup: any LoadEngineeringRollup) {
        _viewModel = State(initialValue: RealEngineeringRollupViewModel(loadEngineeringRollup: loadEngineeringRollup))
    }

    var body: some View {
        EngineeringRollupScreen(viewModel: viewModel)
    }
}
