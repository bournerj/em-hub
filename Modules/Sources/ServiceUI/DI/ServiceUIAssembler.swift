import ServiceComponent
import SwiftUI

/// Builds the Service screens with their real dependencies. The app's
/// navigation calls this without needing to know about view models or use cases.
public struct ServiceUIAssembler {
    private let serviceComponentAssembler: ServiceComponentAssembler

    public init(serviceComponentAssembler: ServiceComponentAssembler) {
        self.serviceComponentAssembler = serviceComponentAssembler
    }

    /// The Head of Engineering's view: service across teams.
    public func makeServiceRollupScreen() -> some View {
        ServiceRollupRoot(loadServiceRollup: serviceComponentAssembler.loadServiceRollup)
    }

    /// The Service overview. Choosing an incident opens it inside this screen,
    /// with a back button.
    /// - Parameter onAddAction: Opens the form for a new action.
    public func makeServiceScreen(onAddAction: @escaping () -> Void) -> some View {
        ServiceRoot(serviceComponentAssembler: serviceComponentAssembler, onAddAction: onAddAction)
    }
}

/// Keeps the view model and the navigation path alive while the app re-draws
/// around the screen.
private struct ServiceRoot: View {
    let serviceComponentAssembler: ServiceComponentAssembler
    let onAddAction: () -> Void
    @State private var viewModel: RealServiceViewModel
    @State private var path: [IncidentRoute] = []

    init(serviceComponentAssembler: ServiceComponentAssembler, onAddAction: @escaping () -> Void) {
        self.serviceComponentAssembler = serviceComponentAssembler
        self.onAddAction = onAddAction
        _viewModel = State(initialValue: RealServiceViewModel(loadService: serviceComponentAssembler.loadService))
    }

    var body: some View {
        NavigationStack(path: $path) {
            ServiceScreen(viewModel: viewModel, onAddAction: onAddAction) { path.append($0) }
                .navigationDestination(for: IncidentRoute.self) { route in
                    IncidentRoot(route: route, loadIncident: serviceComponentAssembler.loadIncident, onAddAction: onAddAction)
                }
        }
    }
}

private struct IncidentRoot: View {
    let route: IncidentRoute
    let onAddAction: () -> Void
    @State private var viewModel: RealIncidentViewModel

    init(route: IncidentRoute, loadIncident: any LoadIncident, onAddAction: @escaping () -> Void) {
        self.onAddAction = onAddAction
        self.route = route
        _viewModel = State(initialValue: RealIncidentViewModel(id: route.id, loadIncident: loadIncident))
    }

    var body: some View {
        IncidentScreen(viewModel: viewModel, route: route, onAddAction: onAddAction)
    }
}

private struct ServiceRollupRoot: View {
    @State private var viewModel: RealServiceRollupViewModel

    init(loadServiceRollup: any LoadServiceRollup) {
        _viewModel = State(initialValue: RealServiceRollupViewModel(loadServiceRollup: loadServiceRollup))
    }

    var body: some View {
        ServiceRollupScreen(viewModel: viewModel)
    }
}
