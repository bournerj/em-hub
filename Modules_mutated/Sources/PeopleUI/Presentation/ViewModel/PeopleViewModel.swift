import Observation
import PeopleComponent

/// Where a screen's data has got to.
public enum LoadState<Value: Equatable>: Equatable {
    case loading
    case loaded(Value)
    case failed(LoadFailure)
}

public enum LoadFailure: Equatable, Sendable {
    case unavailable
    case notFound
    /// The viewer may not see personal information.
    case notPermitted

    init(_ error: PeopleError) {
        switch error {
        case .notFound: self = .notFound
        case .unavailable: self = .unavailable
        case .notPermitted: self = .notPermitted
        }
    }
}

/// What the People screen needs from its view model.
public protocol PeopleViewModel: AnyObject, Observable {
    var state: LoadState<PeopleOverview> { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
}

/// What one person's screen needs from its view model.
public protocol PersonViewModel: AnyObject, Observable {
    var state: LoadState<Person> { get }
    func load() async
    func reload() async
}

@Observable
final class RealPeopleViewModel: PeopleViewModel {
    private(set) var state: LoadState<PeopleOverview> = .loading
    @ObservationIgnored private let loadPeople: any LoadPeople

    init(loadPeople: any LoadPeople) {
        self.loadPeople = loadPeople
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadPeople())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }
}

@Observable
final class RealPersonViewModel: PersonViewModel {
    private(set) var state: LoadState<Person> = .loading
    @ObservationIgnored private let id: String
    @ObservationIgnored private let loadPerson: any LoadPerson

    init(id: String, loadPerson: any LoadPerson) {
        self.id = id
        self.loadPerson = loadPerson
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadPerson(id: id))
        } catch {
            state = .failed(LoadFailure(error))
        }
    }
}
