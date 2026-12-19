import Observation
import RisksComponent

/// Where a screen's data has got to.
public enum LoadState<Value: Equatable>: Equatable {
    case loading
    case loaded(Value)
    case failed(LoadFailure)
}

public enum LoadFailure: Equatable, Sendable {
    case unavailable

    init(_ error: RisksError) {
        switch error {
        case .unavailable: self = .unavailable
        }
    }
}

/// What the Risks and decisions screen needs from its view model.
public protocol RisksViewModel: AnyObject, Observable {
    var state: LoadState<RisksOverview> { get }
    var selectedRiskID: String? { get }
    /// The risk whose panel is open, once the screen has loaded.
    var selectedRisk: Risk? { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
    /// Opens the panel for a risk, or closes it with nil.
    func select(riskID: String?)
}

@Observable
final class RealRisksViewModel: RisksViewModel {
    private(set) var state: LoadState<RisksOverview> = .loading
    private(set) var selectedRiskID: String?
    @ObservationIgnored private let loadRisks: any LoadRisks

    init(loadRisks: any LoadRisks) {
        self.loadRisks = loadRisks
    }

    var selectedRisk: Risk? {
        guard case .loaded(let overview) = state else { return nil }
        return overview.risks.first { $0.id == selectedRiskID }
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadRisks())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }

    func select(riskID: String?) {
        selectedRiskID = riskID
    }
}
