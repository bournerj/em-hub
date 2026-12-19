import LocalStore

/// Test accounts kept in the local database. There are no passwords: this is a
/// stand-in for signing in through the company's identity provider.
struct LocalSessionRepository: SessionRepository {
    private let database: LocalDatabase
    private let setup: OneTimeSetup

    init(database: LocalDatabase) {
        self.database = database
        setup = OneTimeSetup {
            try await database.migrate(module: "session", steps: [
                """
                CREATE TABLE accounts (
                    id TEXT PRIMARY KEY, name TEXT NOT NULL, role TEXT NOT NULL,
                    team TEXT, team_count INTEGER, reports_to TEXT, position INTEGER NOT NULL
                )
                """,
                "CREATE TABLE session (id INTEGER PRIMARY KEY CHECK (id = 1), account_id TEXT NOT NULL)",
            ])
            if try await database.query("SELECT id FROM accounts LIMIT 1").isEmpty {
                for (position, account) in SampleAccounts.all.enumerated() {
                    try await database.execute(
                        "INSERT INTO accounts (id, name, role, team, team_count, reports_to, position) VALUES (?, ?, ?, ?, ?, ?, ?)",
                        account.row(position: position)
                    )
                }
            }
        }
    }

    private func ready() async throws(SessionRepositoryError) {
        do { try await setup.run() } catch { throw .unavailable }
    }

    func accounts() async throws(SessionRepositoryError) -> [Viewer] {
        try await ready()
        do {
            return try await database.query("SELECT * FROM accounts ORDER BY position").compactMap(Self.viewer)
        } catch {
            throw .unavailable
        }
    }

    func currentAccountID() async throws(SessionRepositoryError) -> String? {
        try await ready()
        do {
            return try await database.query("SELECT account_id FROM session WHERE id = 1").first?.text("account_id")
        } catch {
            throw .unavailable
        }
    }

    func signIn(accountID: String) async throws(SessionRepositoryError) {
        try await ready()
        do {
            guard try await !database.query("SELECT id FROM accounts WHERE id = ?", [.text(accountID)]).isEmpty else {
                throw SessionRepositoryError.unknownAccount
            }
            try await database.execute("INSERT OR REPLACE INTO session (id, account_id) VALUES (1, ?)", [.text(accountID)])
        } catch let error as SessionRepositoryError {
            throw error
        } catch {
            throw .unavailable
        }
    }

    func signOut() async throws(SessionRepositoryError) {
        try await ready()
        do { try await database.execute("DELETE FROM session") } catch { throw .unavailable }
    }

    private static func viewer(_ row: SQLRow) -> Viewer? {
        guard let id = row.text("id"), let name = row.text("name") else { return nil }
        let role: Role
        switch row.text("role") {
        case "head": role = .headOfEngineering(teamCount: Int(row.integer("team_count") ?? 0))
        default: role = .engineeringManager(team: row.text("team") ?? "")
        }
        return Viewer(id: id, name: name, role: role, reportsTo: row.text("reports_to"))
    }
}

enum SampleAccounts {
    /// Four engineering managers, one for each team, and the Head of Engineering
    /// they report to. Other components' sample data refers to these ids.
    static let all: [Viewer] = [
        Viewer(id: "sam", name: "Sam Okafor", role: .engineeringManager(team: "Payments"), reportsTo: "morgan"),
        Viewer(id: "ines", name: "Ines Rao", role: .engineeringManager(team: "Identity"), reportsTo: "morgan"),
        Viewer(id: "dev", name: "Dev Patel", role: .engineeringManager(team: "Mobile"), reportsTo: "morgan"),
        Viewer(id: "robin", name: "Robin Hale", role: .engineeringManager(team: "Data"), reportsTo: "morgan"),
        Viewer(id: "morgan", name: "Morgan Ellis", role: .headOfEngineering(teamCount: 4)),
    ]
}

private extension Viewer {
    func row(position: Int) -> [SQLValue] {
        var role = "em"
        var team: SQLValue = .null
        var count: SQLValue = .null
        switch self.role {
        case .engineeringManager(let name): team = .text(name)
        case .headOfEngineering(let teams):
            role = "head"
            count = .integer(Int64(teams))
        }
        return [.text(id), .text(name), .text(role), team, count, .optionalText(reportsTo), .integer(Int64(position))]
    }
}
