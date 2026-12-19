import SwiftUI

/// Something for a screen reader to say, such as "Escalated Priority 2 ticket".
/// Sighted users see the screen change; VoiceOver users need to be told.
public struct DSAnnouncement: Equatable, Sendable {
    /// Different for every announcement, so saying the same thing twice in a row
    /// still counts as a change.
    public let id: Int
    public let text: String

    public init(id: Int, text: String) {
        self.id = id
        self.text = text
    }
}

extension View {
    /// Has VoiceOver say the announcement whenever it changes.
    public func dsAnnouncing(_ announcement: DSAnnouncement?) -> some View {
        onChange(of: announcement) { _, announcement in
            guard let announcement else { return }
            AccessibilityNotification.Announcement(announcement.text).post()
        }
    }
}
