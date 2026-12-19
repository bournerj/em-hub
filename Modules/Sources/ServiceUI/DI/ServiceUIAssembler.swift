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
    public func makeServiceScreen() -> some View {
        ServiceRoot(serviceComponentAssembler: serviceComponentAssembler)
    }
}

/// Keeps the view model and the navigation path alive while the app re-draws
/// around the screen.
private struct ServiceRoot: View {
    let serviceComponentAssembler: ServiceComponentAssembler
    @State private var viewModel: RealServiceViewModel
    @State private var path: [IncidentRoute] = []

    init(serviceComponentAssembler: ServiceComponentAssembler) {
        self.serviceComponentAssembler = serviceComponentAssembler
        _viewModel = State(initialValue: RealServiceViewModel(loadService: serviceComponentAssembler.loadService))
    }

    var body: some View {
        NavigationStack(path: $path) {
            ServiceScreen(viewModel: viewModel) { path.append($0) }
                .navigationDestination(for: IncidentRoute.self) { route in
                    IncidentRoot(route: route, loadIncident: serviceComponentAssembler.loadIncident)
                }
        }
    }
}

private struct IncidentRoot: View {
    let route: IncidentRoute
    @State private var viewModel: RealIncidentViewModel

    init(route: IncidentRoute, loadIncident: any LoadIncident) {
        self.route = route
        _viewModel = State(initialValue: RealIncidentViewModel(id: route.id, loadIncident: loadIncident))
    }

    var body: some View {
        IncidentScreen(viewModel: viewModel, route: route)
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
