import DeliveryComponent
import Observation

/// Where a screen's data has got to.
public enum LoadState<Value: Equatable>: Equatable {
    case loading
    case loaded(Value)
    case failed(LoadFailure)
}

public enum LoadFailure: Equatable, Sendable {
    case unavailable

    init(_ error: DeliveryError) {
        switch error {
        case .unavailable: self = .unavailable
        }
    }
}

/// What the Delivery screen needs from its view model.
public protocol DeliveryViewModel: AnyObject, Observable {
    var state: LoadState<DeliveryOverview> { get }
    var selectedItemID: String? { get }
    /// The work item whose panel is open, once the screen has loaded.
    var selectedItem: WorkItem? { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
    /// Opens the panel for a work item, or closes it with nil.
    func select(itemID: String?)
}

@Observable
final class RealDeliveryViewModel: DeliveryViewModel {
    private(set) var state: LoadState<DeliveryOverview> = .loading
    private(set) var selectedItemID: String?
    @ObservationIgnored private let loadDelivery: any LoadDelivery

    init(loadDelivery: any LoadDelivery) {
        self.loadDelivery = loadDelivery
    }

    var selectedItem: WorkItem? {
        guard case .loaded(let overview) = state else { return nil }
        return overview.items.first { $0.id == selectedItemID }
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadDelivery())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }

    func select(itemID: String?) {
        selectedItemID = itemID
    }
}
