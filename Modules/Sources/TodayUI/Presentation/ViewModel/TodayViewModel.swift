import Observation
import TodayComponent

/// What the Today screen needs from its view model.
public protocol TodayViewModel: AnyObject, Observable {
    var state: TodayScreenState { get }

    /// Follows Today as it loads and changes. Runs until the calling task is
    /// cancelled, so call it from SwiftUI's `.task` modifier.
    func observeToday() async
    /// Loads Today again, after it failed to load.
    func refresh() async
    /// Opens the detail panel for an item, or closes it with nil.
    func select(itemID: String?)
    func updateNote(_ note: String)
    /// Passes the selected item to the Head of Engineering, with the note.
    func escalate() async
    func updateReply(_ reply: String)
    /// Sends the reply to the Head of Engineering on the selected escalated item.
    func sendReply() async
}

public struct TodayScreenState: Equatable {
    public var today: TodayState
    public var selectedItemID: String?
    /// The manager's note to the Head of Engineering, for the selected item.
    public var note: String
    public var isEscalating: Bool
    public var escalationFailure: EscalationFailure?
    public var announcement: ScreenAnnouncement?
    /// The manager's reply to the Head of Engineering, for the selected item.
    public var reply: String
    public var isReplying: Bool
    public var replyFailure: HeadItemActionFailure?

    public init(
        today: TodayState = .loading,
        selectedItemID: String? = nil,
        note: String = "",
        isEscalating: Bool = false,
        escalationFailure: EscalationFailure? = nil,
        announcement: ScreenAnnouncement? = nil,
        reply: String = "",
        isReplying: Bool = false,
        replyFailure: HeadItemActionFailure? = nil
    ) {
        self.reply = reply
        self.isReplying = isReplying
        self.replyFailure = replyFailure
        self.today = today
        self.selectedItemID = selectedItemID
        self.note = note
        self.isEscalating = isEscalating
        self.escalationFailure = escalationFailure
        self.announcement = announcement
    }

    public var selectedItem: AttentionItem? {
        guard case .loaded(let snapshot) = today else { return nil }
        return snapshot.items.first { $0.id == selectedItemID }
    }
}

/// Why escalating did not work, as the user needs to hear it.
public enum EscalationFailure: Equatable, Sendable {
    case unavailable
    case alreadyEscalated
    case personal
    case notFound

    init(_ error: EscalateItemError) {
        switch error {
        case .unavailable: self = .unavailable
        case .alreadyEscalated: self = .alreadyEscalated
        case .personal: self = .personal
        case .notFound: self = .notFound
        }
    }
}
