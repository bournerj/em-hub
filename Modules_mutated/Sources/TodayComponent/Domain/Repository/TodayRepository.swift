// swiftformat:disable all
// swiftlint:disable all

import Foundation

enum TodayRepositoryError: Error, Sendable {
    case notFound
    case unavailable
}

/// Where Today's data comes from. The domain layer owns this protocol; the
/// data layer implements it (dependency inversion), so the use cases never know
/// whether the data is made up, cached or fetched from Jira, GitHub and the rest.
protocol TodayRepository: Sendable {
    /// Emits the current state straight away, then every change. The first
    /// observer starts the first load.
    func observeToday() -> AsyncStream<TodayState>
    /// Fetches Today again, passing through `.loading`.
    func refresh() async
    /// The item as it stands now, if Today has loaded and still has it.
    func item(id: AttentionItem.ID) -> AttentionItem?
    /// Passes the item to the Head of Engineering with the manager's note.
    func escalate(itemID: AttentionItem.ID, note: String) async throws(TodayRepositoryError)
    /// Adds the manager's message to an escalated item's thread.
    func reply(itemID: AttentionItem.ID, text: String) async throws(TodayRepositoryError)
}
