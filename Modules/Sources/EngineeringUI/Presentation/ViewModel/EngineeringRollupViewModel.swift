import Observation
import EngineeringComponent

/// What the Head of Engineering's Engineering screen needs from its view model.
public protocol EngineeringRollupViewModel: AnyObject, Observable {
    var state: LoadState<EngineeringRollup> { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
}

@Observable
final class RealEngineeringRollupViewModel: EngineeringRollupViewModel {
    private(set) var state: LoadState<EngineeringRollup> = .loading
    @ObservationIgnored private let loadEngineeringRollup: any LoadEngineeringRollup

    init(loadEngineeringRollup: any LoadEngineeringRollup) {
        self.loadEngineeringRollup = loadEngineeringRollup
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadEngineeringRollup())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }
}
