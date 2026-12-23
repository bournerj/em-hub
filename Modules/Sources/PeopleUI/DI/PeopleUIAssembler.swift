import PeopleComponent
import SwiftUI

/// Builds the People screens with their real dependencies. The app's
/// navigation calls this without needing to know about view models or use cases.
public struct PeopleUIAssembler {
    private let peopleComponentAssembler: PeopleComponentAssembler

    public init(peopleComponentAssembler: PeopleComponentAssembler) {
        self.peopleComponentAssembler = peopleComponentAssembler
    }

    /// The Head of Engineering's view: people across teams.
    public func makePeopleRollupScreen() -> some View {
        PeopleRollupRoot(loadPeopleRollup: peopleComponentAssembler.loadPeopleRollup)
    }

    /// The People overview. Choosing a person opens their record inside this
    /// screen, with a back button.
    /// - Parameter onAddAction: Opens the form for a new action.
    public func makePeopleScreen(onAddAction: @escaping () -> Void) -> some View {
        PeopleRoot(peopleComponentAssembler: peopleComponentAssembler, onAddAction: onAddAction)
    }
}

/// Keeps the view model and the navigation path alive while the app re-draws
/// around the screen.
private struct PeopleRoot: View {
    let peopleComponentAssembler: PeopleComponentAssembler
    let onAddAction: () -> Void
    @State private var viewModel: RealPeopleViewModel
    @State private var path: [PersonRoute] = []

    init(peopleComponentAssembler: PeopleComponentAssembler, onAddAction: @escaping () -> Void) {
        self.peopleComponentAssembler = peopleComponentAssembler
        self.onAddAction = onAddAction
        _viewModel = State(initialValue: RealPeopleViewModel(loadPeople: peopleComponentAssembler.loadPeople))
    }

    var body: some View {
        NavigationStack(path: $path) {
            PeopleScreen(viewModel: viewModel) { path.append($0) }
                .navigationDestination(for: PersonRoute.self) { route in
                    PersonRoot(route: route, loadPerson: peopleComponentAssembler.loadPerson, onAddAction: onAddAction)
                }
        }
    }
}

private struct PersonRoot: View {
    let route: PersonRoute
    let onAddAction: () -> Void
    @State private var viewModel: RealPersonViewModel

    init(route: PersonRoute, loadPerson: any LoadPerson, onAddAction: @escaping () -> Void) {
        self.onAddAction = onAddAction
        self.route = route
        _viewModel = State(initialValue: RealPersonViewModel(id: route.id, loadPerson: loadPerson))
    }

    var body: some View {
        PersonScreen(viewModel: viewModel, route: route, onAddAction: onAddAction)
    }
}

private struct PeopleRollupRoot: View {
    @State private var viewModel: RealPeopleRollupViewModel

    init(loadPeopleRollup: any LoadPeopleRollup) {
        _viewModel = State(initialValue: RealPeopleRollupViewModel(loadPeopleRollup: loadPeopleRollup))
    }

    var body: some View {
        PeopleRollupScreen(viewModel: viewModel)
    }
}
