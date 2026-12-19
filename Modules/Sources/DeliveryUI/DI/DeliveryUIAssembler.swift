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

    public func makeDeliveryScreen() -> some View {
        DeliveryRoot(loadDelivery: deliveryComponentAssembler.loadDelivery)
    }
}

/// Keeps the view model alive while the app re-draws around the screen.
private struct DeliveryRoot: View {
    @State private var viewModel: RealDeliveryViewModel

    init(loadDelivery: any LoadDelivery) {
        _viewModel = State(initialValue: RealDeliveryViewModel(loadDelivery: loadDelivery))
    }

    var body: some View {
        DeliveryScreen(viewModel: viewModel)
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
