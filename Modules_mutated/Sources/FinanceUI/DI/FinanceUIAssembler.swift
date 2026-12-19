import FinanceComponent
import SwiftUI

/// Builds the Finance screens with their real dependencies. The app's
/// navigation calls this without needing to know about view models or use cases.
public struct FinanceUIAssembler {
    private let financeComponentAssembler: FinanceComponentAssembler

    public init(financeComponentAssembler: FinanceComponentAssembler) {
        self.financeComponentAssembler = financeComponentAssembler
    }

    /// The Head of Engineering's view: finance across teams.
    public func makeFinanceRollupScreen() -> some View {
        FinanceRollupRoot(loadFinanceRollup: financeComponentAssembler.loadFinanceRollup)
    }

    /// The Finance overview. Choosing a service opens it inside this screen,
    /// with a back button.
    public func makeFinanceScreen() -> some View {
        FinanceRoot(financeComponentAssembler: financeComponentAssembler)
    }
}

/// Keeps the view model and the navigation path alive while the app re-draws
/// around the screen.
private struct FinanceRoot: View {
    let financeComponentAssembler: FinanceComponentAssembler
    @State private var viewModel: RealFinanceViewModel
    @State private var path: [ServiceRoute] = []

    init(financeComponentAssembler: FinanceComponentAssembler) {
        self.financeComponentAssembler = financeComponentAssembler
        _viewModel = State(initialValue: RealFinanceViewModel(loadFinance: financeComponentAssembler.loadFinance))
    }

    var body: some View {
        NavigationStack(path: $path) {
            FinanceScreen(viewModel: viewModel) { path.append($0) }
                .navigationDestination(for: ServiceRoute.self) { route in
                    ServiceRecordRoot(route: route, loadServiceRecord: financeComponentAssembler.loadServiceRecord)
                }
        }
    }
}

private struct ServiceRecordRoot: View {
    let route: ServiceRoute
    @State private var viewModel: RealServiceRecordViewModel

    init(route: ServiceRoute, loadServiceRecord: any LoadServiceRecord) {
        self.route = route
        _viewModel = State(initialValue: RealServiceRecordViewModel(id: route.id, loadServiceRecord: loadServiceRecord))
    }

    var body: some View {
        ServiceRecordScreen(viewModel: viewModel, route: route)
    }
}

private struct FinanceRollupRoot: View {
    @State private var viewModel: RealFinanceRollupViewModel

    init(loadFinanceRollup: any LoadFinanceRollup) {
        _viewModel = State(initialValue: RealFinanceRollupViewModel(loadFinanceRollup: loadFinanceRollup))
    }

    var body: some View {
        FinanceRollupScreen(viewModel: viewModel)
    }
}
