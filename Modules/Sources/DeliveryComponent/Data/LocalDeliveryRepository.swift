import Foundation
import LocalStore

/// Delivery data whose lead time history is kept in the local database. Each
/// week's median is a measurement, so the headline figure and the chart read
/// the same rows. A team's screen reads that team's own series.
///
/// The sprint, board, milestones and dependencies are still made up. It waits
/// `delay` before each load, like a network would.
struct LocalDeliveryRepository: DeliveryRepository {
    private let leadTime: LeadTimeStore
    private let team: String?
    private let delay: Duration
    private let now: @Sendable () -> Date

    /// - Parameter team: Whose lead time to show; everyone's if nil.
    init(database: LocalDatabase, team: String?, delay: Duration, now: @escaping @Sendable () -> Date = { .now }) {
        leadTime = LeadTimeStore(database: database)
        self.team = team
        self.delay = delay
        self.now = now
    }

    func overview() async throws(DeliveryRepositoryError) -> DeliveryOverview {
        try? await Task.sleep(for: delay)
        do {
            let today = now()
            try await leadTime.ingest(team: team, now: today)
            return SampleDeliveryData.overview(now: today, leadTime: try await leadTime.history(team: team, now: today))
        } catch {
            throw .unavailable
        }
    }
}
