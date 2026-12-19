import Observation
import TodayComponent

/// Where the Head of Engineering's Today has got to.
public enum RollupLoadState: Equatable {
    case loading
    case loaded(TodayRollup)
    case failed
}

/// What the Head of Engineering's Today screen needs from its view model.
public protocol TodayRollupViewModel: AnyObject, Observable {
    var state: RollupLoadState { get }
    /// Loads the screen's data the first time it is shown, and does nothing
    /// after that, so going back to the screen doesn't flash a spinner.
    func load() async
    /// Loads again, after a failure.
    func reload() async

    /// The escalation whose panel is open, if any.
    var selectedItem: HeadItem? { get }
    var draft: String { get }
    var isAcknowledging: Bool { get }
    var isReplying: Bool { get }
    var actionFailure: HeadItemActionFailure? { get }
    var announcement: ScreenAnnouncement? { get }

    /// Opens the panel for an item, or closes it with nil.
    func select(itemID: String?)
    func updateDraft(_ draft: String)
    func acknowledge() async
    func reply() async
}

/// Why acknowledging or replying did not work, as the user needs to hear it.
public enum HeadItemActionFailure: Equatable, Sendable {
    case unavailable
    case gone

    init(_ error: HeadItemActionError) {
        self = error == .notFound ? .gone : .unavailable
    }

    init(_ error: ReplyToEscalationError) {
        self = error == .notFound ? .gone : .unavailable
    }
}

@Observable
final class RealTodayRollupViewModel: TodayRollupViewModel {
    private(set) var state: RollupLoadState = .loading
    private(set) var selectedID: String?
    private(set) var draft = ""
    private(set) var isAcknowledging = false
    private(set) var isReplying = false
    private(set) var actionFailure: HeadItemActionFailure?
    private(set) var announcement: ScreenAnnouncement?

    @ObservationIgnored private let loadTodayRollup: any LoadTodayRollup
    @ObservationIgnored private let acknowledgeHeadItem: any AcknowledgeHeadItem
    @ObservationIgnored private let replyToHeadItem: any ReplyToHeadItem
    @ObservationIgnored private var announcements = AnnouncementCounter()

    init(
        loadTodayRollup: any LoadTodayRollup,
        acknowledgeHeadItem: any AcknowledgeHeadItem,
        replyToHeadItem: any ReplyToHeadItem
    ) {
        self.loadTodayRollup = loadTodayRollup
        self.acknowledgeHeadItem = acknowledgeHeadItem
        self.replyToHeadItem = replyToHeadItem
    }

    var selectedItem: HeadItem? {
        guard case .loaded(let rollup) = state else { return nil }
        return rollup.items.first { $0.id == selectedID }
    }

    func load() async {
        if case .loaded = state { return }
        await reload()
    }

    func reload() async {
        state = .loading
        do {
            state = .loaded(try await loadTodayRollup())
        } catch {
            state = .failed
        }
    }

    func select(itemID: String?) {
        guard selectedID != itemID else { return }
        selectedID = itemID
        draft = ""
        actionFailure = nil
    }

    func updateDraft(_ draft: String) {
        self.draft = draft
    }

    func acknowledge() async {
        guard let item = selectedItem, !isAcknowledging, !isReplying else { return }
        isAcknowledging = true
        actionFailure = nil
        defer { isAcknowledging = false }
        do {
            apply(try await acknowledgeHeadItem(itemID: item.id))
            announcement = announcements.make(.itemAcknowledged, subject: item.title)
        } catch {
            actionFailure = HeadItemActionFailure(error)
        }
    }

    func reply() async {
        guard let item = selectedItem, !isReplying, !isAcknowledging else { return }
        isReplying = true
        actionFailure = nil
        defer { isReplying = false }
        do {
            apply(try await replyToHeadItem(itemID: item.id, text: draft))
            draft = ""
            announcement = announcements.make(.replySent, subject: item.title)
        } catch {
            actionFailure = HeadItemActionFailure(error)
        }
    }

    private func apply(_ item: HeadItem) {
        if case .loaded(let rollup) = state { state = .loaded(rollup.replacing(item)) }
    }
}
