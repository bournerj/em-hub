import Foundation
import LocalStore

/// The viewer's own actions, kept in the local database. Completing one keeps
/// the row and records when, so it's still there for 1:1 prep and reviews.
/// It waits `delay` before each call, like a network would, so the loading
/// states can be seen.
struct LocalActionsRepository: ActionsRepository {
    private let database: LocalDatabase
    private let ownerID: String
    private let delay: Duration
    private let now: @Sendable () -> Date
    private let setup: OneTimeSetup

    init(
        database: LocalDatabase, ownerID: String, audience: ActionsAudience, delay: Duration,
        now: @escaping @Sendable () -> Date = { .now }
    ) {
        self.database = database
        self.ownerID = ownerID
        self.delay = delay
        self.now = now
        setup = OneTimeSetup {
            try await database.migrate(module: "actions", steps: [
                """
                CREATE TABLE actions (
                    id TEXT PRIMARY KEY, owner_id TEXT NOT NULL, action_id TEXT NOT NULL, title TEXT NOT NULL,
                    source TEXT NOT NULL, due REAL NOT NULL, completed_at REAL
                )
                """,
                "CREATE INDEX actions_owner ON actions(owner_id)",
            ])
            // Each account starts with its own made-up list the first time it is used.
            if try await database.query("SELECT id FROM actions WHERE owner_id = ? LIMIT 1", [.text(ownerID)]).isEmpty {
                for action in SampleActionsData.actions(for: audience, now: now()) {
                    try await Self.insert(
                        id: action.id, title: action.title, source: action.source, due: action.due, ownerID: ownerID, into: database
                    )
                }
            }
        }
    }

    private static func insert(
        id: String, title: String, source: ActionSource, due: Date, ownerID: String, into database: LocalDatabase
    ) async throws {
        try await database.execute(
            "INSERT INTO actions (id, owner_id, action_id, title, source, due) VALUES (?, ?, ?, ?, ?, ?)",
            [.text("\(ownerID):\(id)"), .text(ownerID), .text(id), .text(title), .text(source.stored), .date(due)]
        )
    }

    func openActions() async throws(ActionsRepositoryError) -> [OpenAction] {
        try? await Task.sleep(for: delay)
        do {
            try await setup.run()
            let rows = try await database.query(
                "SELECT * FROM actions WHERE owner_id = ? AND completed_at IS NULL ORDER BY due", [.text(ownerID)]
            )
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: now())
            return rows.compactMap { row in
                guard let id = row.text("action_id"), let title = row.text("title"), let due = row.date("due"),
                      let source = ActionSource(stored: row.text("source") ?? "") else { return nil }
                let days = calendar.dateComponents([.day], from: today, to: calendar.startOfDay(for: due)).day ?? 0
                return OpenAction(id: id, title: title, source: source, due: due, dueIn: .seconds(days * 86400))
            }
        } catch {
            throw .unavailable
        }
    }

    func doneActions(limit: Int) async throws(ActionsRepositoryError) -> [DoneAction] {
        do {
            try await setup.run()
            let rows = try await database.query(
                "SELECT * FROM actions WHERE owner_id = ? AND completed_at IS NOT NULL ORDER BY completed_at DESC LIMIT ?",
                [.text(ownerID), .integer(Int64(limit))]
            )
            return rows.compactMap { row in
                guard let id = row.text("action_id"), let title = row.text("title"), let completed = row.date("completed_at"),
                      let source = ActionSource(stored: row.text("source") ?? "") else { return nil }
                return DoneAction(id: id, title: title, source: source, completed: completed)
            }
        } catch {
            throw .unavailable
        }
    }

    func add(_ action: NewAction) async throws(ActionsRepositoryError) {
        try? await Task.sleep(for: delay / 2)
        do {
            try await setup.run()
            try await Self.insert(
                id: UUID().uuidString, title: action.title, source: action.source,
                due: Calendar.current.startOfDay(for: action.due), ownerID: ownerID, into: database
            )
        } catch {
            throw .unavailable
        }
    }

    func complete(id: String) async throws(ActionsRepositoryError) {
        try? await Task.sleep(for: delay / 2)
        do {
            try await setup.run()
            let match = try await database.query(
                "SELECT id FROM actions WHERE owner_id = ? AND action_id = ? AND completed_at IS NULL", [.text(ownerID), .text(id)]
            )
            guard !match.isEmpty else { throw ActionsRepositoryError.notFound }
            try await database.execute(
                "UPDATE actions SET completed_at = ? WHERE owner_id = ? AND action_id = ?", [.date(now()), .text(ownerID), .text(id)]
            )
        } catch let error as ActionsRepositoryError {
            throw error
        } catch {
            throw .unavailable
        }
    }

    func reopen(id: String) async throws(ActionsRepositoryError) {
        try? await Task.sleep(for: delay / 2)
        do {
            try await setup.run()
            let match = try await database.query(
                "SELECT id FROM actions WHERE owner_id = ? AND action_id = ? AND completed_at IS NOT NULL", [.text(ownerID), .text(id)]
            )
            guard !match.isEmpty else { throw ActionsRepositoryError.notFound }
            try await database.execute(
                "UPDATE actions SET completed_at = NULL WHERE owner_id = ? AND action_id = ?", [.text(ownerID), .text(id)]
            )
        } catch let error as ActionsRepositoryError {
            throw error
        } catch {
            throw .unavailable
        }
    }
}

private extension ActionSource {
    var stored: String {
        switch self {
        case .area(let area): "area:\(area.rawValue)"
        case .escalation: "escalation"
        }
    }

    init?(stored: String) {
        if stored == "escalation" {
            self = .escalation
        } else if stored.hasPrefix("area:"), let area = ActionArea(rawValue: String(stored.dropFirst(5))) {
            self = .area(area)
        } else {
            return nil
        }
    }
}
