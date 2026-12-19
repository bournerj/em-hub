import GoalsComponent
import Observation

/// Where a screen's data has got to.
public enum LoadState<Value: Equatable>: Equatable {
    case loading
    case loaded(Value)
    case failed(LoadFailure)
}

public enum LoadFailure: Equatable, Sendable {
    case unavailable

    init(_ error: GoalsError) {
        switch error {
        case .unavailable: self = .unavailable
        }
    }
}

/// What the Goals screen needs from its view model.
public protocol GoalsViewModel: AnyObject, Observable {
    var state: LoadState<GoalsOverview> { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
}

@Observable
final class RealGoalsViewModel: GoalsViewModel {
    private(set) var state: LoadState<GoalsOverview> = .loading
    @ObservationIgnored private let loadGoals: any LoadGoals

    init(loadGoals: any LoadGoals) {
        self.loadGoals = loadGoals
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadGoals())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }
}
