import Observation
import SecurityComponent

/// Where a screen's data has got to.
public enum LoadState<Value: Equatable>: Equatable {
    case loading
    case loaded(Value)
    case failed(LoadFailure)
}

public enum LoadFailure: Equatable, Sendable {
    case unavailable

    init(_ error: SecurityError) {
        switch error {
        case .unavailable: self = .unavailable
        }
    }
}

/// What the Security screen needs from its view model.
public protocol SecurityViewModel: AnyObject, Observable {
    var state: LoadState<SecurityOverview> { get }
    var selectedVulnerabilityID: String? { get }
    /// The vulnerability whose panel is open, once the screen has loaded.
    var selectedVulnerability: Vulnerability? { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
    /// Opens the panel for a vulnerability, or closes it with nil.
    func select(vulnerabilityID: String?)
}

@Observable
final class RealSecurityViewModel: SecurityViewModel {
    private(set) var state: LoadState<SecurityOverview> = .loading
    private(set) var selectedVulnerabilityID: String?
    @ObservationIgnored private let loadSecurity: any LoadSecurity

    init(loadSecurity: any LoadSecurity) {
        self.loadSecurity = loadSecurity
    }

    var selectedVulnerability: Vulnerability? {
        guard case .loaded(let overview) = state else { return nil }
        return overview.vulnerabilities.first { $0.id == selectedVulnerabilityID }
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadSecurity())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }

    func select(vulnerabilityID: String?) {
        selectedVulnerabilityID = vulnerabilityID
    }
}
