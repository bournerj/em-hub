import DeliveryComponent
import SwiftUI

/// Builds the Delivery screen with its real dependencies. The app's navigation
/// calls this without needing to know about view models or use cases.
public struct DeliveryUIAssembler {
    private let deliveryComponentAssembler: DeliveryComponentAssembler

    public init(deliveryComponentAssembler: DeliveryComponentAssembler) {
        self.deliveryComponentAssembler = deliveryComponentAssembler
    }

    /// The Head of Engineering's view: delivery across teams.
    public func makeDeliveryRollupScreen() -> some View {
        DeliveryRollupRoot(loadDeliveryRollup: deliveryComponentAssembler.loadDeliveryRollup)
    }

    /// - Parameter onAddAction: Opens the form for a new action.
    public func makeDeliveryScreen(onAddAction: @escaping () -> Void) -> some View {
        DeliveryRoot(loadDelivery: deliveryComponentAssembler.loadDelivery, onAddAction: onAddAction)
    }
}

/// Keeps the view model alive while the app re-draws around the screen.
private struct DeliveryRoot: View {
    @State private var viewModel: RealDeliveryViewModel

    private let onAddAction: () -> Void

    init(loadDelivery: any LoadDelivery, onAddAction: @escaping () -> Void) {
        self.onAddAction = onAddAction
        _viewModel = State(initialValue: RealDeliveryViewModel(loadDelivery: loadDelivery))
    }

    var body: some View {
        DeliveryScreen(viewModel: viewModel, onAddAction: onAddAction)
    }
}

private struct DeliveryRollupRoot: View {
    @State private var viewModel: RealDeliveryRollupViewModel

    init(loadDeliveryRollup: any LoadDeliveryRollup) {
        _viewModel = State(initialValue: RealDeliveryRollupViewModel(loadDeliveryRollup: loadDeliveryRollup))
    }

    var body: some View {
        DeliveryRollupScreen(viewModel: viewModel)
    }
}
