import Foundation

/// One figure for one thing in one period, such as the cost of one service on
/// one day. Keyed by `(metric, scope, period)`: recording the same key again
/// replaces the figure, so an ingest can be re-run safely.
public struct MeasurementPoint: Hashable, Sendable {
    /// What is measured, such as `cost.daily`.
    public let metric: String
    /// What it is measured for, such as `total` or `service:ledger-service`.
    public let scope: String
    /// When, as text that sorts in date order, such as `2026-12-17` (see `MeasurementPeriod`).
    public let period: String
    public let value: Double
    /// Which way of calculating the figure was used. When a definition changes,
    /// bump this, so history from before can be recomputed or marked as a break.
    public let definitionVersion: Int
    /// When the figure was last worked out.
    public let asOf: Date

    public init(metric: String, scope: String, period: String, value: Double, definitionVersion: Int = 1, asOf: Date) {
        self.metric = metric
        self.scope = scope
        self.period = period
        self.value = value
        self.definitionVersion = definitionVersion
        self.asOf = asOf
    }
}

/// Writing periods as text that sorts in date order.
public enum MeasurementPeriod {
    /// "2026-12-17".
    public static func day(_ date: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    /// The start of the day a period names, or nil if it isn't a day.
    public static func date(ofDay period: String, calendar: Calendar = .current) -> Date? {
        let parts = period.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, period.count == 10 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
}

extension MeasurementPeriod {
    /// The calendar weeks are counted in: ISO 8601, so weeks start on Monday and
    /// week 1 is the one with the year's first Thursday.
    private static func isoCalendar(like calendar: Calendar) -> Calendar {
        var iso = Calendar(identifier: .iso8601)
        iso.timeZone = calendar.timeZone
        return iso
    }

    /// The week a date is in, such as "2026-W50". Weeks sort in date order, also across new year.
    public static func week(_ date: Date, calendar: Calendar = .current) -> String {
        let iso = isoCalendar(like: calendar)
        let parts = iso.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return String(format: "%04d-W%02d", parts.yearForWeekOfYear ?? 0, parts.weekOfYear ?? 0)
    }

    /// The Monday a week starts on, or nil if the period isn't a week.
    public static func date(ofWeek period: String, calendar: Calendar = .current) -> Date? {
        let pieces = period.split(separator: "-W")
        guard pieces.count == 2, period.count == 8, let year = Int(pieces[0]), let week = Int(pieces[1]) else { return nil }
        let iso = isoCalendar(like: calendar)
        return iso.date(from: DateComponents(weekday: 2, weekOfYear: week, yearForWeekOfYear: year))
    }
}

/// The history of measurements: figures kept per period so screens can show
/// how things are changing. Screens query this rather than keeping figures
/// of their own, so two screens can't disagree. Several components share the
/// one table, each writing its own metrics.
public struct MeasurementStore: Sendable {
    private let database: LocalDatabase
    private let setup: OneTimeSetup

    public init(database: LocalDatabase) {
        self.database = database
        setup = OneTimeSetup {
            try await database.migrate(module: "measurements", steps: [
                """
                CREATE TABLE measurements (
                    metric TEXT NOT NULL, scope TEXT NOT NULL, period TEXT NOT NULL, value REAL NOT NULL,
                    definition_version INTEGER NOT NULL, as_of REAL NOT NULL,
                    PRIMARY KEY (metric, scope, period)
                )
                """,
            ])
        }
    }

    /// Saves figures, replacing any already kept for the same metric, scope and period.
    public func record(_ measurements: [MeasurementPoint]) async throws {
        try await setup.run()
        try await database.transaction(measurements.map { measurement in
            (
                """
                INSERT OR REPLACE INTO measurements (metric, scope, period, value, definition_version, as_of)
                VALUES (?, ?, ?, ?, ?, ?)
                """,
                [.text(measurement.metric), .text(measurement.scope), .text(measurement.period), .real(measurement.value),
                 .integer(Int64(measurement.definitionVersion)), .date(measurement.asOf)]
            )
        })
    }

    /// A metric's figures for one scope, oldest first, from `from` to `through`
    /// inclusive. Leave out a limit to leave that end open.
    public func series(metric: String, scope: String, from: String? = nil, through: String? = nil) async throws -> [MeasurementPoint] {
        try await setup.run()
        let rows = try await database.query(
            """
            SELECT * FROM measurements WHERE metric = ? AND scope = ? AND period >= ? AND period <= ? ORDER BY period
            """,
            [.text(metric), .text(scope), .text(from ?? ""), .text(through ?? "\u{10FFFF}")]
        )
        return rows.compactMap(Self.measurement)
    }

    /// The newest figure for a metric and scope, if there is one.
    public func latest(metric: String, scope: String) async throws -> MeasurementPoint? {
        try await setup.run()
        return try await database.query(
            "SELECT * FROM measurements WHERE metric = ? AND scope = ? ORDER BY period DESC LIMIT 1", [.text(metric), .text(scope)]
        ).compactMap(Self.measurement).first
    }

    /// Every scope that has figures for a metric, in name order.
    public func scopes(metric: String) async throws -> [String] {
        try await setup.run()
        return try await database.query(
            "SELECT DISTINCT scope FROM measurements WHERE metric = ? ORDER BY scope", [.text(metric)]
        ).compactMap { $0.text("scope") }
    }

    private static func measurement(_ row: SQLRow) -> MeasurementPoint? {
        guard let metric = row.text("metric"), let scope = row.text("scope"), let period = row.text("period"),
              let value = row.real("value"), let version = row.integer("definition_version"), let asOf = row.date("as_of")
        else { return nil }
        return MeasurementPoint(metric: metric, scope: scope, period: period, value: value, definitionVersion: Int(version), asOf: asOf)
    }
}
