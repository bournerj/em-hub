import EngineeringComponent
import Observation

/// What the Engineering screen needs from its view model.
public protocol EngineeringViewModel: AnyObject, Observable {
    var state: LoadState<EngineeringOverview> { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
}

/// What a repository screen needs from its view model.
public protocol RepositoryViewModel: AnyObject, Observable {
    var state: LoadState<RepositoryDetail> { get }
    func load() async
    func reload() async
}

@Observable
final class RealEngineeringViewModel: EngineeringViewModel {
    private(set) var state: LoadState<EngineeringOverview> = .loading
    @ObservationIgnored private let loadEngineering: any LoadEngineering

    init(loadEngineering: any LoadEngineering) {
        self.loadEngineering = loadEngineering
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadEngineering())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }
}

@Observable
final class RealRepositoryViewModel: RepositoryViewModel {
    private(set) var state: LoadState<RepositoryDetail> = .loading
    @ObservationIgnored private let id: String
    @ObservationIgnored private let loadRepository: any LoadRepository

    init(id: String, loadRepository: any LoadRepository) {
        self.id = id
        self.loadRepository = loadRepository
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadRepository(id: id))
        } catch {
            state = .failed(LoadFailure(error))
        }
    }
}

extension LoadFailure {
    init(_ error: EngineeringError) {
        switch error {
        case .notFound: self = .notFound
        case .unavailable: self = .unavailable
        }
    }
}
