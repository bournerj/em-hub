import Foundation
import LocalStore

/// The team risk and decision log, kept in the local database. It belongs to
/// the organisation, not to an account, so every account reads the same rows;
/// the use case decides what each audience may see. The first use fills the
/// tables with made-up entries. Dates are stored as given; how long until a
/// review is worked out at read time. It waits `delay` before each risks load,
/// like a network would, so the loading state can be seen.
struct LocalRisksRepository: RisksRepository {
    private let database: LocalDatabase
    private let delay: Duration
    private let now: @Sendable () -> Date
    private let setup: OneTimeSetup

    init(database: LocalDatabase, delay: Duration, now: @escaping @Sendable () -> Date = { .now }) {
        self.database = database
        self.delay = delay
        self.now = now
        setup = OneTimeSetup {
            try await database.migrate(module: "risks", steps: [
                """
                CREATE TABLE risks (
                    id TEXT PRIMARY KEY, title TEXT NOT NULL, summary TEXT NOT NULL, level INTEGER NOT NULL,
                    owner TEXT NOT NULL, teams TEXT NOT NULL, sharing TEXT NOT NULL, raised REAL NOT NULL,
                    review REAL NOT NULL, service TEXT, mitigation TEXT NOT NULL, acknowledged REAL
                )
                """,
                """
                CREATE TABLE decisions (
                    id TEXT PRIMARY KEY, title TEXT NOT NULL, reason TEXT NOT NULL, decided REAL NOT NULL,
                    teams TEXT NOT NULL, is_shared INTEGER NOT NULL
                )
                """,
            ])
            if try await database.query("SELECT id FROM risks LIMIT 1").isEmpty {
                let today = now()
                var statements: [(sql: String, parameters: [SQLValue])] = []
                for risk in SampleRisksData.risks(now: today) {
                    statements.append((
                        """
                        INSERT INTO risks (id, title, summary, level, owner, teams, sharing, raised, review, service, mitigation, acknowledged)
                        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                        """,
                        [.text(risk.id), .text(risk.title), .text(risk.summary), .integer(Int64(risk.level.rawValue)),
                         .text(risk.owner), .text(risk.teams.stored), .text(risk.sharing.stored), .date(risk.raised),
                         .date(risk.review), .optionalText(risk.service), .text(risk.mitigation.stored),
                         .optionalDate(risk.acknowledged)]
                    ))
                }
                for decision in SampleRisksData.decisions(now: today) {
                    statements.append((
                        "INSERT INTO decisions (id, title, reason, decided, teams, is_shared) VALUES (?, ?, ?, ?, ?, ?)",
                        [.text(decision.id), .text(decision.title), .text(decision.reason), .date(decision.decided),
                         .text(decision.teams.stored), .bool(decision.isShared)]
                    ))
                }
                try await database.transaction(statements)
            }
        }
    }

    func risks() async throws(RisksRepositoryError) -> [Risk] {
        try? await Task.sleep(for: delay)
        do {
            try await setup.run()
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: now())
            return try await database.query("SELECT * FROM risks").compactMap { row in
                guard let id = row.text("id"), let title = row.text("title"), let summary = row.text("summary"),
                      let level = row.integer("level").flatMap({ RiskLevel(rawValue: Int($0)) }),
                      let owner = row.text("owner"), let sharing = RiskSharing(stored: row.text("sharing") ?? ""),
                      let raised = row.date("raised"), let review = row.date("review") else { return nil }
                let days = calendar.dateComponents([.day], from: today, to: calendar.startOfDay(for: review)).day ?? 0
                return Risk(
                    id: id, title: title, summary: summary, level: level, owner: owner,
                    teams: [String](stored: row.text("teams")), sharing: sharing, raised: raised, review: review,
                    reviewIn: .seconds(days * 86400), service: row.text("service"),
                    mitigation: [String](stored: row.text("mitigation")), acknowledged: row.date("acknowledged")
                )
            }
        } catch {
            throw .unavailable
        }
    }

    func decisions() async throws(RisksRepositoryError) -> [Decision] {
        do {
            try await setup.run()
            return try await database.query("SELECT * FROM decisions").compactMap { row in
                guard let id = row.text("id"), let title = row.text("title"), let reason = row.text("reason"),
                      let decided = row.date("decided") else { return nil }
                return Decision(
                    id: id, title: title, reason: reason, decided: decided, teams: [String](stored: row.text("teams")),
                    isShared: row.bool("is_shared")
                )
            }
        } catch {
            throw .unavailable
        }
    }
}

private extension RiskSharing {
    var stored: String {
        switch self {
        case .teamOnly: "teamOnly"
        case .shared: "shared"
        case .escalated: "escalated"
        }
    }

    init?(stored: String) {
        switch stored {
        case "teamOnly": self = .teamOnly
        case "shared": self = .shared
        case "escalated": self = .escalated
        default: return nil
        }
    }
}

/// Lists of words are kept as a JSON array in one column.
private extension Array where Element == String {
    var stored: String {
        (try? String(data: JSONEncoder().encode(self), encoding: .utf8)) ?? "[]"
    }

    init(stored: String?) {
        self = stored.flatMap { try? JSONDecoder().decode([String].self, from: Data($0.utf8)) } ?? []
    }
}
