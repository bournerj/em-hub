import Foundation

/// Something for a screen reader to announce, such as "Escalated …". Sighted
/// users see the screen change; VoiceOver users need to be told. The view turns
/// it into text in the user's language.
public struct ScreenAnnouncement: Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        /// The subject is the item's title.
        case itemEscalated
        /// The subject is the item's title.
        case itemAcknowledged
        /// The subject is the item's title.
        case replySent
    }

    /// Different for every announcement, so saying the same thing twice in a row
    /// still counts as a change.
    public let id: Int
    public let kind: Kind
    /// The user's own text: an item's title.
    public let subject: String

    public init(id: Int, kind: Kind, subject: String) {
        self.id = id
        self.kind = kind
        self.subject = subject
    }
}

/// Hands out announcements with increasing ids.
struct AnnouncementCounter {
    private var count = 0

    mutating func make(_ kind: ScreenAnnouncement.Kind, subject: String) -> ScreenAnnouncement {
        count += 1
        return ScreenAnnouncement(
            id: count,
            kind: kind,
            subject: subject.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }
}
