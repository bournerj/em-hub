import Foundation
import LocalStore

/// Keeps and reads lead time as measurements, one series per team (or one for
/// everyone). Both the team's own Delivery screen and the Head of Engineering's
/// rollup read through this, so the two can't disagree.
///
/// There is no Jira or GitHub connection yet, so `ingest` stands in for the
/// nightly job: it adds a made-up median for every one of the last twelve
/// whole weeks that has no figure yet, which also gives history on the first run.
struct LeadTimeStore: Sendable {
    /// What is kept: the median days from first commit to production, per week.
    static let metric = "lead_time.median_days"
    /// Version 1: first commit to running in production, for work that reached
    /// production in the week.
    static let definitionVersion = 1

    private let store: MeasurementStore

    init(database: LocalDatabase) {
        store = MeasurementStore(database: database)
    }

    /// Whose figures: a team's, or everyone's when there is no team.
    static func scope(team: String?) -> String { team.map { "team:\($0)" } ?? "all" }

    func ingest(team: String?, now: Date) async throws {
        let weeks = SampleDeliveryData.leadTimeWeekStarts(now: now)
        guard let first = weeks.first, let last = weeks.last else { return }
        let scope = Self.scope(team: team)
        let kept = Set(try await store.series(
            metric: Self.metric, scope: scope, from: MeasurementPeriod.week(first), through: MeasurementPeriod.week(last)
        ).map(\.period))
        try await store.record(weeks.compactMap { monday in
            guard !kept.contains(MeasurementPeriod.week(monday)) else { return nil }
            return MeasurementPoint(
                metric: Self.metric, scope: scope, period: MeasurementPeriod.week(monday),
                value: SampleDeliveryData.leadTimeDays(weekStarting: monday, team: team),
                definitionVersion: Self.definitionVersion, asOf: now
            )
        })
    }

    /// The last twelve whole weeks, oldest first. A week with no figure is left out.
    func history(team: String?, now: Date) async throws -> LeadTimeHistory {
        let weeks = SampleDeliveryData.leadTimeWeekStarts(now: now)
        guard let first = weeks.first, let last = weeks.last else { return LeadTimeHistory(firstWeek: now, medianDays: []) }
        let points = try await store.series(
            metric: Self.metric, scope: Self.scope(team: team), from: MeasurementPeriod.week(first), through: MeasurementPeriod.week(last)
        )
        let firstKept = points.first.flatMap { MeasurementPeriod.date(ofWeek: $0.period) } ?? first
        return LeadTimeHistory(firstWeek: firstKept, medianDays: points.map(\.value))
    }
}
