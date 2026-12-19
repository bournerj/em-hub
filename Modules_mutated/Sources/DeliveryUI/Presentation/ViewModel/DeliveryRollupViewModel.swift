import Observation
import DeliveryComponent

/// What the Head of Engineering's Delivery screen needs from its view model.
public protocol DeliveryRollupViewModel: AnyObject, Observable {
    var state: LoadState<DeliveryRollup> { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
}

@Observable
final class RealDeliveryRollupViewModel: DeliveryRollupViewModel {
    private(set) var state: LoadState<DeliveryRollup> = .loading
    @ObservationIgnored private let loadDeliveryRollup: any LoadDeliveryRollup

    init(loadDeliveryRollup: any LoadDeliveryRollup) {
        self.loadDeliveryRollup = loadDeliveryRollup
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadDeliveryRollup())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }
}
