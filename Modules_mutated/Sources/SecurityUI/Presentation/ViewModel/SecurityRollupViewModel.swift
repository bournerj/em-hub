import Observation
import SecurityComponent

/// What the Head of Engineering's Security screen needs from its view model.
public protocol SecurityRollupViewModel: AnyObject, Observable {
    var state: LoadState<SecurityRollup> { get }
    func load() async
    func reload() async
}

@Observable
final class RealSecurityRollupViewModel: SecurityRollupViewModel {
    private(set) var state: LoadState<SecurityRollup> = .loading
    @ObservationIgnored private let loadSecurityRollup: any LoadSecurityRollup

    init(loadSecurityRollup: any LoadSecurityRollup) {
        self.loadSecurityRollup = loadSecurityRollup
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadSecurityRollup())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }
}
