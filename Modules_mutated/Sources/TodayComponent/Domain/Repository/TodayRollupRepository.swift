// swiftformat:disable all
// swiftlint:disable all

import Foundation

enum TodayRollupRepositoryError: Error, Sendable {
    case unavailable
    case notFound
}

/// Where the Head of Engineering's Today comes from.
protocol TodayRollupRepository: Sendable {
    func rollup() async throws(TodayRollupRepositoryError) -> TodayRollup
    /// One item as it is now, without waiting for a network.
    func item(id: String) async -> HeadItem?
    /// Marks an escalation as seen, which lets its manager know.
    func acknowledge(itemID: String) async throws(TodayRollupRepositoryError) -> HeadItem
    /// Adds a message to an escalation's thread. A reply also acknowledges it.
    func reply(itemID: String, text: String) async throws(TodayRollupRepositoryError) -> HeadItem
}
