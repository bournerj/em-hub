import Observation
import ServiceComponent

/// Where a screen's data has got to.
public enum LoadState<Value: Equatable>: Equatable {
    case loading
    case loaded(Value)
    case failed(LoadFailure)
}

public enum LoadFailure: Equatable, Sendable {
    case unavailable
    case notFound

    init(_ error: ServiceError) {
        switch error {
        case .notFound: self = .notFound
        case .unavailable: self = .unavailable
        }
    }
}

/// What the Service screen needs from its view model.
public protocol ServiceViewModel: AnyObject, Observable {
    var state: LoadState<ServiceOverview> { get }
    var selectedTicketID: String? { get }
    /// The ticket whose panel is open, once the screen has loaded.
    var selectedTicket: SupportTicket? { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
    /// Opens the panel for a ticket, or closes it with nil.
    func select(ticketID: String?)
}

/// What an incident screen needs from its view model.
public protocol IncidentViewModel: AnyObject, Observable {
    var state: LoadState<IncidentDetail> { get }
    func load() async
    func reload() async
}

@Observable
final class RealServiceViewModel: ServiceViewModel {
    private(set) var state: LoadState<ServiceOverview> = .loading
    private(set) var selectedTicketID: String?
    @ObservationIgnored private let loadService: any LoadService

    init(loadService: any LoadService) {
        self.loadService = loadService
    }

    var selectedTicket: SupportTicket? {
        guard case .loaded(let overview) = state else { return nil }
        return overview.tickets.first { $0.id == selectedTicketID }
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadService())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }

    func select(ticketID: String?) {
        selectedTicketID = ticketID
    }
}

@Observable
final class RealIncidentViewModel: IncidentViewModel {
    private(set) var state: LoadState<IncidentDetail> = .loading
    @ObservationIgnored private let id: String
    @ObservationIgnored private let loadIncident: any LoadIncident

    init(id: String, loadIncident: any LoadIncident) {
        self.id = id
        self.loadIncident = loadIncident
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadIncident(id: id))
        } catch {
            state = .failed(LoadFailure(error))
        }
    }
}
