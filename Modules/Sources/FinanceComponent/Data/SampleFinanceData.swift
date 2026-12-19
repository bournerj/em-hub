import EMCore
import Foundation

private func gbp(_ value: Decimal) -> Money { Money(value) }

enum SampleFinanceData {
    private static let calendar = Calendar.current

    private static func yesterday(_ now: Date) -> Date {
        calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: now)) ?? now
    }

    /// The first day of the month that yesterday is in.
    private static func firstDay(_ now: Date) -> Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: yesterday(now))) ?? now
    }

    private static func dayCount(_ now: Date) -> Int { calendar.component(.day, from: yesterday(now)) }

    /// How a made-up cost behaves: ordinary days repeat `pattern`, and the last
    /// day, when the figures were first made up, costs `last`.
    struct CostProfile {
        let pattern: [Decimal]
        let last: Decimal

        /// What an ordinary day costs. `day` counts from 1.
        func ordinary(day: Int) -> Decimal { pattern[(day - 1) % pattern.count] }
    }

    static let totalProfile = CostProfile(
        pattern: [1290, 1310, 1350, 1280, 1240, 1220, 1360, 1220, 1330, 1370, 1390, 1280, 1260, 1370, 1400, 1300], last: 1940
    )

    static let serviceProfiles: [String: CostProfile] = [
        "payments-api": CostProfile(pattern: [700, 715, 730, 705, 690, 685, 725, 740, 720, 735], last: 735),
        "checkout-web": CostProfile(pattern: [400, 415, 420, 405, 395, 390, 425, 410, 405, 415], last: 398),
        "ledger-service": CostProfile(pattern: [234, 236, 240, 228, 224, 220, 244, 252, 240, 248, 252, 232, 228, 248, 252], last: 612),
    ]

    /// A run of ordinary days, then a last day costing the profile's `last`.
    private static func series(_ profile: CostProfile, now: Date) -> CostSeries {
        let days = dayCount(now)
        let ordinary = (0..<max(days - 1, 0)).map { profile.pattern[$0 % profile.pattern.count] }
        return CostSeries(firstDay: firstDay(now), costs: ordinary + [profile.last])
    }

    /// The first day of the month the cost figures are for: the month yesterday is in.
    static func monthStart(now: Date) -> Date { firstDay(now) }

    /// Yesterday, the last day with a cost figure.
    static func lastCostDay(now: Date) -> Date { yesterday(now) }

    private static func date(_ now: Date, day: Int, hour: Int, minute: Int) -> Date {
        var parts = calendar.dateComponents([.year, .month], from: yesterday(now))
        parts.day = day
        parts.hour = hour
        parts.minute = minute
        return calendar.date(from: parts) ?? now
    }

    private static func next(month: Int, day: Int, now: Date) -> (date: Date, days: Int) {
        let start = calendar.startOfDay(for: now)
        let year = calendar.component(.year, from: now)
        let due = [year, year + 1]
            .compactMap { calendar.date(from: DateComponents(year: $0, month: month, day: day)) }
            .first { $0 >= start } ?? start
        return (due, calendar.dateComponents([.day], from: start, to: due).day ?? 0)
    }

    /// - Parameters:
    ///   - total: The cost series to use for the whole bill; made up if nil.
    ///   - serviceSeries: Cost series by service id; made up for any not given.
    static func overview(now: Date, total givenTotal: CostSeries? = nil, serviceSeries: [String: CostSeries] = [:]) -> FinanceOverview {
        let total = givenTotal ?? series(totalProfile, now: now)
        let daysInMonth = calendar.range(of: .day, in: .month, for: total.firstDay)?.count ?? 30
        let forecast = total.forecast(daysInMonth: daysInMonth)
        let budget = gbp(41_000)

        let services = records(now: now, series: serviceSeries)
            .map { ServiceCost(id: $0.id, name: $0.name, average: $0.series.average, yesterday: $0.series.yesterday, monthToDate: $0.series.monthToDate) }
            .sorted { $0.monthToDate.amount > $1.monthToDate.amount }

        return FinanceOverview(
            month: total.firstDay,
            metrics: [
                .init(kind: .yesterday, measure: .money(total.yesterday), note: .aboveAverage(total.aboveAverage),
                      tone: total.spikeDay == nil ? .neutral : .bad),
                .init(kind: .monthToDate, measure: .money(total.monthToDate), note: .monthRange(from: total.firstDay, to: total.lastDay), tone: .neutral),
                .init(kind: .forecast, measure: .money(forecast), note: .budget(budget), tone: forecast.amount > budget.amount ? .warn : .good),
                .init(kind: .costPerThousandPayments, measure: .money(gbp(Decimal(string: "1.84")!)), note: .downFrom(gbp(Decimal(string: "1.96")!)), tone: .good),
                .init(kind: .aiSpend, measure: .money(gbp(610)), note: .monthToDate, tone: .neutral),
            ],
            series: total,
            services: Array(services.prefix(3)),
            licences: [
                licence("flags", "Feature flags", 4_800, month: 1, day: 4, now: now),
                licence("errors", "Error tracking", 7_200, month: 2, day: 1, now: now),
            ]
        )
    }

    private static func licence(_ id: String, _ product: String, _ yearly: Decimal, month: Int, day: Int, now: Date) -> Licence {
        let due = next(month: month, day: day, now: now)
        return Licence(id: id, product: product, yearly: gbp(yearly), renews: due.date, renewsIn: .seconds(due.days * 86400))
    }

    static func records(now: Date, series stored: [String: CostSeries] = [:]) -> [ServiceRecord] {
        [
            ServiceRecord(
                id: "payments-api", name: "payments-api", team: "Payments",
                metrics: [
                    .init(kind: .costYesterday, measure: .money(gbp(735)), note: .average(gbp(720)), tone: .neutral),
                    .init(kind: .monthToDate, measure: .money(gbp(0)), note: .monthToDate, tone: .neutral),
                    .init(kind: .uptime, measure: .percent(0.9995, decimals: 2), note: .target(.percent(0.999, decimals: 1)), tone: .good),
                    .init(kind: .responseP95, measure: .milliseconds(240), note: .level, tone: .neutral),
                    .init(kind: .errorBudgetLeft, measure: .percent(0.62, decimals: 0), note: .thisMonth, tone: .neutral),
                ],
                series: stored["payments-api"] ?? series(serviceProfiles["payments-api"]!, now: now),
                drivers: [], events: []
            ),
            ServiceRecord(
                id: "checkout-web", name: "checkout-web", team: "Checkout",
                metrics: [
                    .init(kind: .costYesterday, measure: .money(gbp(398)), note: .average(gbp(410)), tone: .neutral),
                    .init(kind: .monthToDate, measure: .money(gbp(0)), note: .monthToDate, tone: .neutral),
                    .init(kind: .uptime, measure: .percent(0.9996, decimals: 2), note: .target(.percent(0.999, decimals: 1)), tone: .good),
                    .init(kind: .responseP95, measure: .milliseconds(310), note: .level, tone: .neutral),
                    .init(kind: .errorBudgetLeft, measure: .percent(0.88, decimals: 0), note: .thisMonth, tone: .good),
                ],
                series: stored["checkout-web"] ?? series(serviceProfiles["checkout-web"]!, now: now),
                drivers: [], events: []
            ),
            ServiceRecord(
                id: "ledger-service", name: "ledger-service", team: "Payments",
                metrics: [
                    .init(kind: .costYesterday, measure: .money(gbp(612)), note: .average(gbp(240)), tone: .bad),
                    .init(kind: .monthToDate, measure: .money(gbp(0)), note: .monthToDate, tone: .neutral),
                    .init(kind: .uptime, measure: .percent(0.9998, decimals: 2), note: .target(.percent(0.999, decimals: 1)), tone: .good),
                    .init(kind: .responseP95, measure: .milliseconds(180), note: .level, tone: .neutral),
                    .init(kind: .errorBudgetLeft, measure: .percent(0.81, decimals: 0), note: .thisMonth, tone: .good),
                ],
                series: stored["ledger-service"] ?? series(serviceProfiles["ledger-service"]!, now: now),
                drivers: [
                    CostDriver(id: "compute", resource: "Database compute", average: gbp(130), yesterday: gbp(455)),
                    CostDriver(id: "storage", resource: "Storage", average: gbp(60), yesterday: gbp(62)),
                    CostDriver(id: "network", resource: "Network and logs", average: gbp(50), yesterday: gbp(95)),
                ],
                events: [
                    CostEvent(id: "e1", time: date(now, day: calendar.component(.day, from: yesterday(now)), hour: 2, minute: 0), text: "Migration rehearsal started"),
                    CostEvent(id: "e2", time: date(now, day: calendar.component(.day, from: yesterday(now)), hour: 9, minute: 15), text: "Log level raised to debug"),
                ]
            ),
        ].map(withFiguresFromSeries)
    }

    /// Cost figures in a record come from its own series, so they agree with the overview.
    private static func withFiguresFromSeries(_ record: ServiceRecord) -> ServiceRecord {
        let series = record.series
        let metrics = record.metrics.map { figure -> FinanceFigure<RecordMetricKind> in
            switch figure.kind {
            case .costYesterday:
                .init(kind: .costYesterday, measure: .money(series.yesterday), note: .average(series.average),
                      tone: costTone(average: series.average.amount, actual: series.yesterday.amount))
            case .monthToDate:
                .init(kind: .monthToDate, measure: .money(series.monthToDate), note: .monthRange(from: series.firstDay, to: series.lastDay), tone: .neutral)
            default: figure
            }
        }
        return ServiceRecord(id: record.id, name: record.name, team: record.team, metrics: metrics, series: series, drivers: record.drivers, events: record.events)
    }
}
