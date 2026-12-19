import Observation
import PeopleComponent

/// What the Head of Engineering's People screen needs from its view model.
public protocol PeopleRollupViewModel: AnyObject, Observable {
    var state: LoadState<PeopleRollup> { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
}

@Observable
final class RealPeopleRollupViewModel: PeopleRollupViewModel {
    private(set) var state: LoadState<PeopleRollup> = .loading
    @ObservationIgnored private let loadPeopleRollup: any LoadPeopleRollup

    init(loadPeopleRollup: any LoadPeopleRollup) {
        self.loadPeopleRollup = loadPeopleRollup
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadPeopleRollup())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }
}
