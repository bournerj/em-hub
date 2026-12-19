import Foundation
import LocalStore

/// Delivery data whose lead time history is kept in the local database. Each
/// week's median is a measurement, so the headline figure and the chart read
/// the same rows.
///
/// There is no Jira or GitHub connection yet, so it stands in for the nightly
/// ingest: on each load it adds a made-up median for every one of the last
/// twelve whole weeks that it doesn't have yet, which also gives history on the
/// first run. The sprint, board, milestones and dependencies are still made up.
/// It waits `delay` before each load, like a network would.
struct LocalDeliveryRepository: DeliveryRepository {
    /// What is kept: the median days from first commit to production, per week.
    static let metric = "lead_time.median_days"
    /// Whose it is. Per-team figures will need the ingest to know teams.
    static let scope = "all"
    /// Version 1: first commit to running in production, for work that reached
    /// production in the week.
    static let definitionVersion = 1

    private let store: MeasurementStore
    private let delay: Duration
    private let now: @Sendable () -> Date

    init(database: LocalDatabase, delay: Duration, now: @escaping @Sendable () -> Date = { .now }) {
        store = MeasurementStore(database: database)
        self.delay = delay
        self.now = now
    }

    func overview() async throws(DeliveryRepositoryError) -> DeliveryOverview {
        try? await Task.sleep(for: delay)
        do {
            let today = now()
            try await ingest(now: today)
            return SampleDeliveryData.overview(now: today, leadTime: try await history(now: today))
        } catch {
            throw .unavailable
        }
    }

    private func ingest(now: Date) async throws {
        let weeks = SampleDeliveryData.leadTimeWeekStarts(now: now)
        guard let first = weeks.first, let last = weeks.last else { return }
        let kept = Set(try await store.series(
            metric: Self.metric, scope: Self.scope, from: MeasurementPeriod.week(first), through: MeasurementPeriod.week(last)
        ).map(\.period))
        try await store.record(weeks.compactMap { monday in
            guard !kept.contains(MeasurementPeriod.week(monday)) else { return nil }
            return MeasurementPoint(
                metric: Self.metric, scope: Self.scope, period: MeasurementPeriod.week(monday),
                value: SampleDeliveryData.leadTimeDays(weekStarting: monday), definitionVersion: Self.definitionVersion, asOf: now
            )
        })
    }

    /// The last twelve whole weeks, oldest first. A week with no figure is left out.
    private func history(now: Date) async throws -> LeadTimeHistory {
        let weeks = SampleDeliveryData.leadTimeWeekStarts(now: now)
        guard let first = weeks.first, let last = weeks.last else { return LeadTimeHistory(firstWeek: now, medianDays: []) }
        let points = try await store.series(
            metric: Self.metric, scope: Self.scope, from: MeasurementPeriod.week(first), through: MeasurementPeriod.week(last)
        )
        let firstKept = points.first.flatMap { MeasurementPeriod.date(ofWeek: $0.period) } ?? first
        return LeadTimeHistory(firstWeek: firstKept, medianDays: points.map(\.value))
    }
}
