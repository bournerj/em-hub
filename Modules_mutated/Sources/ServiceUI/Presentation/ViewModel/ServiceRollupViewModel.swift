import Observation
import ServiceComponent

/// What the Head of Engineering's Service screen needs from its view model.
public protocol ServiceRollupViewModel: AnyObject, Observable {
    var state: LoadState<ServiceRollup> { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
}

@Observable
final class RealServiceRollupViewModel: ServiceRollupViewModel {
    private(set) var state: LoadState<ServiceRollup> = .loading
    @ObservationIgnored private let loadServiceRollup: any LoadServiceRollup

    init(loadServiceRollup: any LoadServiceRollup) {
        self.loadServiceRollup = loadServiceRollup
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadServiceRollup())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }
}
