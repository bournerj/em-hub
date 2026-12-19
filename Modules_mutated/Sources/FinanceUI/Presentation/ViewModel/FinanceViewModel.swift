import FinanceComponent
import Observation

/// Where a screen's data has got to.
public enum LoadState<Value: Equatable>: Equatable {
    case loading
    case loaded(Value)
    case failed(LoadFailure)
}

public enum LoadFailure: Equatable, Sendable {
    case unavailable
    case notFound

    init(_ error: FinanceError) {
        switch error {
        case .notFound: self = .notFound
        case .unavailable: self = .unavailable
        }
    }
}

/// What the Finance screen needs from its view model.
public protocol FinanceViewModel: AnyObject, Observable {
    var state: LoadState<FinanceOverview> { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async
}

/// What one service's screen needs from its view model.
public protocol ServiceRecordViewModel: AnyObject, Observable {
    var state: LoadState<ServiceRecord> { get }
    func load() async
    func reload() async
}

@Observable
final class RealFinanceViewModel: FinanceViewModel {
    private(set) var state: LoadState<FinanceOverview> = .loading
    @ObservationIgnored private let loadFinance: any LoadFinance

    init(loadFinance: any LoadFinance) {
        self.loadFinance = loadFinance
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadFinance())
        } catch {
            state = .failed(LoadFailure(error))
        }
    }
}

@Observable
final class RealServiceRecordViewModel: ServiceRecordViewModel {
    private(set) var state: LoadState<ServiceRecord> = .loading
    @ObservationIgnored private let id: String
    @ObservationIgnored private let loadServiceRecord: any LoadServiceRecord

    init(id: String, loadServiceRecord: any LoadServiceRecord) {
        self.id = id
        self.loadServiceRecord = loadServiceRecord
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadServiceRecord(id: id))
        } catch {
            state = .failed(LoadFailure(error))
        }
    }
}
