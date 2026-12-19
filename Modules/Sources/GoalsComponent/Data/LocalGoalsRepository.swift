import Foundation
import LocalStore

/// The company and team objectives, kept in the local database. They belong to
/// the organisation, not to an account, so every account reads the same rows;
/// the use case decides what each audience may see. The first use fills the
/// tables with made-up objectives. It waits `delay` before each load, like a
/// network would, so the loading state can be seen.
struct LocalGoalsRepository: GoalsRepository {
    private let database: LocalDatabase
    private let delay: Duration
    private let now: @Sendable () -> Date
    private let setup: OneTimeSetup

    init(database: LocalDatabase, delay: Duration, now: @escaping @Sendable () -> Date = { .now }) {
        self.database = database
        self.delay = delay
        self.now = now
        setup = OneTimeSetup {
            try await database.migrate(module: "goals", steps: [
                "CREATE TABLE company_objectives (id TEXT PRIMARY KEY, title TEXT NOT NULL, position INTEGER NOT NULL)",
                """
                CREATE TABLE team_objectives (
                    id TEXT PRIMARY KEY, company_id TEXT NOT NULL, title TEXT NOT NULL, team TEXT NOT NULL,
                    progress INTEGER NOT NULL, status TEXT NOT NULL, position INTEGER NOT NULL
                )
                """,
                """
                CREATE TABLE key_results (
                    id TEXT NOT NULL, objective_id TEXT NOT NULL, title TEXT NOT NULL, kind TEXT NOT NULL,
                    number REAL, other INTEGER, label TEXT, amount TEXT, position INTEGER NOT NULL,
                    PRIMARY KEY (objective_id, id)
                )
                """,
            ])
            if try await database.query("SELECT id FROM company_objectives LIMIT 1").isEmpty {
                try await database.transaction(SampleGoalsData.companyObjectives(now: now()).insertStatements)
            }
        }
    }

    func period() -> GoalPeriod {
        let components = Calendar.current.dateComponents([.year, .month], from: now())
        return GoalPeriod(year: components.year ?? 0, quarter: ((components.month ?? 1) - 1) / 3 + 1)
    }

    func companyObjectives() async throws(GoalsRepositoryError) -> [CompanyObjective] {
        try? await Task.sleep(for: delay)
        do {
            try await setup.run()
            let companies = try await database.query("SELECT * FROM company_objectives ORDER BY position")
            let teams = try await database.query("SELECT * FROM team_objectives ORDER BY position")
            let results = try await database.query("SELECT * FROM key_results ORDER BY position")

            let keyResults = Dictionary(grouping: results.compactMap(\.keyResult), by: \.objectiveID)
            let objectives = Dictionary(grouping: teams.compactMap { row -> (String, TeamObjective)? in
                guard let id = row.text("id"), let company = row.text("company_id"), let title = row.text("title"),
                      let team = row.text("team"), let progress = row.integer("progress"),
                      let status = ObjectiveStatus(stored: row.text("status") ?? "") else { return nil }
                return (company, TeamObjective(
                    id: id, title: title, team: team, progress: Int(progress), status: status,
                    keyResults: keyResults[id]?.map(\.result) ?? []
                ))
            }, by: \.0)

            return companies.compactMap { row in
                guard let id = row.text("id"), let title = row.text("title") else { return nil }
                return CompanyObjective(id: id, title: title, teamObjectives: objectives[id]?.map(\.1) ?? [])
            }
        } catch {
            throw .unavailable
        }
    }
}

private extension Array where Element == CompanyObjective {
    var insertStatements: [(sql: String, parameters: [SQLValue])] {
        var statements: [(sql: String, parameters: [SQLValue])] = []
        for (companyIndex, company) in enumerated() {
            statements.append((
                "INSERT INTO company_objectives (id, title, position) VALUES (?, ?, ?)",
                [.text(company.id), .text(company.title), .integer(Int64(companyIndex))]
            ))
            for (index, objective) in company.teamObjectives.enumerated() {
                statements.append((
                    "INSERT INTO team_objectives (id, company_id, title, team, progress, status, position) VALUES (?, ?, ?, ?, ?, ?, ?)",
                    [.text(objective.id), .text(company.id), .text(objective.title), .text(objective.team),
                     .integer(Int64(objective.progress)), .text(objective.status.stored), .integer(Int64(index))]
                ))
                for (resultIndex, result) in objective.keyResults.enumerated() {
                    let (kind, number, other, label, amount) = result.value.stored
                    statements.append((
                        """
                        INSERT INTO key_results (id, objective_id, title, kind, number, other, label, amount, position)
                        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
                        """,
                        [.text(result.id), .text(objective.id), .text(result.title), .text(kind),
                         number.map(SQLValue.real) ?? .null, other.map { .integer(Int64($0)) } ?? .null,
                         .optionalText(label), .optionalText(amount), .integer(Int64(resultIndex))]
                    ))
                }
            }
        }
        return statements
    }
}

private extension SQLRow {
    var keyResult: (objectiveID: String, result: KeyResult)? {
        guard let id = text("id"), let objective = text("objective_id"), let title = text("title"),
              let value = KeyResultValue(kind: text("kind") ?? "", number: real("number"), other: integer("other").map(Int.init),
                                         label: text("label"), amount: text("amount")) else { return nil }
        return (objective, KeyResult(id: id, title: title, value: value))
    }
}

private extension ObjectiveStatus {
    var stored: String {
        switch self {
        case .onTrack: "onTrack"
        case .atRisk: "atRisk"
        case .offTrack: "offTrack"
        }
    }

    init?(stored: String) {
        switch stored {
        case "onTrack": self = .onTrack
        case "atRisk": self = .atRisk
        case "offTrack": self = .offTrack
        default: return nil
        }
    }
}

private extension MeasureUnit {
    var stored: String {
        switch self {
        case .milliseconds: "milliseconds"
        case .percent: "percent"
        case .perWeek: "perWeek"
        }
    }

    init?(stored: String?) {
        switch stored {
        case "milliseconds": self = .milliseconds
        case "percent": self = .percent
        case "perWeek": self = .perWeek
        default: return nil
        }
    }
}

private extension KeyResultValue {
    /// The columns this value is kept in: kind, number, a second whole number, a label, and an exact amount.
    var stored: (kind: String, number: Double?, other: Int?, label: String?, amount: String?) {
        switch self {
        case .measure(let value, let unit): ("measure", value, nil, unit.stored, nil)
        case .currency(let amount, let code): ("currency", nil, nil, code, "\(amount)")
        case .date(let date): ("date", date.timeIntervalSince1970, nil, nil, nil)
        case .fraction(let done, let total): ("fraction", Double(done), total, nil, nil)
        case .done: ("done", nil, nil, nil, nil)
        case .notYet: ("notYet", nil, nil, nil, nil)
        }
    }

    init?(kind: String, number: Double?, other: Int?, label: String?, amount: String?) {
        switch kind {
        case "measure":
            guard let number, let unit = MeasureUnit(stored: label) else { return nil }
            self = .measure(number, unit)
        case "currency":
            guard let amount, let value = Decimal(string: amount, locale: Locale(identifier: "en_US_POSIX")), let label else { return nil }
            self = .currency(value, code: label)
        case "date":
            guard let number else { return nil }
            self = .date(Date(timeIntervalSince1970: number))
        case "fraction":
            guard let number, let other else { return nil }
            self = .fraction(done: Int(number), of: other)
        case "done": self = .done
        case "notYet": self = .notYet
        default: return nil
        }
    }
}
