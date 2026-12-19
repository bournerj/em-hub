import Observation
import FinanceComponent

/// What the Head of Engineering's Finance screen needs from its view model.
public protocol FinanceRollupViewModel: AnyObject, Observable {
    var state: LoadState<FinanceRollup> { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
}

@Observable
final class RealFinanceRollupViewModel: FinanceRollupViewModel {
    private(set) var state: LoadState<FinanceRollup> = .loading
    @ObservationIgnored private let loadFinanceRollup: any LoadFinanceRollup

    init(loadFinanceRollup: any LoadFinanceRollup) {
        self.loadFinanceRollup = loadFinanceRollup
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadFinanceRollup())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }
}
