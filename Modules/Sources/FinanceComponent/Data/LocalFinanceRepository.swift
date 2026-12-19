import Foundation
import LocalStore

/// Finance figures whose history is kept in the local database. Each day's cost
/// is a measurement, so the Finance screen draws its chart from the same rows
/// any other screen would read, rather than from a list it makes up each time.
///
/// There is no cloud bill yet, so it stands in for the nightly ingest: on each
/// load it adds a made-up figure for every day since the last one it has, up to
/// yesterday. The first time, it also makes up yesterday's spike that the
/// design shows. The rest of the screen (budget, licences, drivers) is still
/// made up. It waits `delay` before each load, like a network would.
struct LocalFinanceRepository: FinanceRepository {
    /// The metric every daily cost is kept under, with the scope saying whose it is.
    static let metric = "cost.daily"
    static let totalScope = "total"
    static func serviceScope(_ id: String) -> String { "service:\(id)" }

    private let store: MeasurementStore
    private let delay: Duration
    private let now: @Sendable () -> Date

    init(database: LocalDatabase, delay: Duration, now: @escaping @Sendable () -> Date = { .now }) {
        store = MeasurementStore(database: database)
        self.delay = delay
        self.now = now
    }

    func overview() async throws(FinanceRepositoryError) -> FinanceOverview {
        try? await Task.sleep(for: delay)
        do {
            let today = now()
            try await ingest(now: today)
            return SampleFinanceData.overview(
                now: today, total: try await costs(Self.totalScope, now: today), serviceSeries: try await serviceCosts(now: today)
            )
        } catch {
            throw .unavailable
        }
    }

    func serviceRecord(id: String) async throws(FinanceRepositoryError) -> ServiceRecord {
        try? await Task.sleep(for: delay)
        do {
            let today = now()
            try await ingest(now: today)
            let records = SampleFinanceData.records(now: today, series: try await serviceCosts(now: today))
            guard let record = records.first(where: { $0.id == id }) else { throw FinanceRepositoryError.notFound }
            return record
        } catch let error as FinanceRepositoryError {
            throw error
        } catch {
            throw .unavailable
        }
    }

    // MARK: Ingest

    /// Adds the days between the last figure kept and yesterday, for every scope.
    private func ingest(now: Date) async throws {
        let first = SampleFinanceData.monthStart(now: now)
        let last = SampleFinanceData.lastCostDay(now: now)
        guard last >= first else { return }
        let days = Calendar.current.dateComponents([.day], from: first, to: last).day.map { $0 + 1 } ?? 0
        let profiles = [Self.totalScope: SampleFinanceData.totalProfile]
            .merging(SampleFinanceData.serviceProfiles.map { (Self.serviceScope($0.key), $0.value) }) { $1 }

        for (scope, profile) in profiles {
            let kept = Set(try await store.series(
                metric: Self.metric, scope: scope, from: MeasurementPeriod.day(first), through: MeasurementPeriod.day(last)
            ).map(\.period))
            // With nothing kept yet this is the first time: yesterday is the spike.
            let isFirstTime = kept.isEmpty
            var added: [MeasurementPoint] = []
            for offset in 0..<days {
                guard let day = Calendar.current.date(byAdding: .day, value: offset, to: first) else { continue }
                let period = MeasurementPeriod.day(day)
                guard !kept.contains(period) else { continue }
                let cost = isFirstTime && offset == days - 1 ? profile.last : profile.ordinary(day: offset + 1)
                added.append(MeasurementPoint(
                    metric: Self.metric, scope: scope, period: period, value: NSDecimalNumber(decimal: cost).doubleValue, asOf: now
                ))
            }
            try await store.record(added)
        }
    }

    // MARK: Reading

    /// The month's daily costs for one scope, from the first of the month to yesterday.
    private func costs(_ scope: String, now: Date) async throws -> CostSeries {
        let first = SampleFinanceData.monthStart(now: now)
        let points = try await store.series(
            metric: Self.metric, scope: scope, from: MeasurementPeriod.day(first),
            through: MeasurementPeriod.day(SampleFinanceData.lastCostDay(now: now))
        )
        return CostSeries(firstDay: first, costs: points.map { Self.money($0.value) })
    }

    private func serviceCosts(now: Date) async throws -> [String: CostSeries] {
        var result: [String: CostSeries] = [:]
        for id in SampleFinanceData.serviceProfiles.keys {
            result[id] = try await costs(Self.serviceScope(id), now: now)
        }
        return result
    }

    /// A stored figure as pounds and pence, without the noise a binary fraction brings.
    private static func money(_ value: Double) -> Decimal {
        Decimal(string: String(format: "%.2f", value)) ?? 0
    }
}
