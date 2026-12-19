// swiftformat:disable all
// swiftlint:disable all

import EMCore
import Foundation
import LocalStore

/// Who is using Today, as far as escalations are concerned.
public struct TodayIdentity: Hashable, Sendable {
    public let accountID: String
    public let name: String
    /// The team an engineering manager looks after. Empty for the Head of Engineering.
    public let team: String
    /// The account an escalation goes to.
    public let reportsTo: String?
    /// Their name, shown as who has the item.
    public let reportsToName: String?

    public init(accountID: String, name: String, team: String, reportsTo: String?, reportsToName: String?) {
        self.accountID = accountID
        self.name = name
        self.team = team
        self.reportsTo = reportsTo
        self.reportsToName = reportsToName
    }

    /// The first made-up engineering manager, for previews and tests.
    static let sampleManager = TodayIdentity(accountID: "sam", name: "Sam Okafor", team: "Payments", reportsTo: "morgan", reportsToName: "Morgan Ellis")
    /// The made-up Head of Engineering, for previews and tests.
    static let sampleHead = TodayIdentity(accountID: "morgan", name: "Morgan Ellis", team: "", reportsTo: nil, reportsToName: nil)
}

/// An escalation as it is stored: one manager passing one item up to the person
/// they report to, and the conversation that follows.
struct EscalationRecord: Hashable, Sendable {
    /// "<manager's account>:<item id>", so two managers can escalate the same item.
    var id: String
    var itemID: String
    var areaName: String
    var title: String
    var summary: String
    var teams: [String]
    var fromID: String
    var fromName: String
    var toID: String
    var toName: String
    var escalatedAt: Date
    var isAcknowledged: Bool
    var thread: [ThreadMessage]

    static func id(from accountID: String, item itemID: String) -> String { "\(accountID):\(itemID)" }

    var response: EscalationResponse { EscalationResponse(isAcknowledged: isAcknowledged, thread: thread) }

    private func waiting(now: Date) -> Duration { .seconds(max(0, Int(now.timeIntervalSince(escalatedAt)))) }

    func headItem(now: Date) -> HeadItem {
        HeadItem(
            id: id, level: .escalated, title: title, teams: teams, detail: summary, escalatedBy: fromName,
            waiting: waiting(now: now), thread: thread, isAcknowledged: isAcknowledged
        )
    }

    func attentionItem(now: Date) -> AttentionItem {
        if __SwiftMutator.environment["EscalationStore_SwapTernary_64_84_2712"] != nil {
        AttentionItem(
            id: itemID, level: .escalated, area: Area(rawValue: areaName) ?? .today, title: title, detail: summary,
            summary: summary, owner: toName.isEmpty  ? .person(toName) :  .unassigned , waiting: waiting(now: now), facts: [], response: response
        )
        } else {
        AttentionItem(
            id: itemID, level: .escalated, area: Area(rawValue: areaName) ?? .today, title: title, detail: summary,
            summary: summary, owner: toName.isEmpty ? .unassigned : .person(toName), waiting: waiting(now: now), facts: [], response: response
        )
        }
    }
}

enum SampleEscalations {
    /// Escalations that exist the first time the app runs. They come from the
    /// made-up accounts in the session component.
    static func seed(now: Date) -> [EscalationRecord] {
        func record(
            _ from: (id: String, name: String, team: String), _ item: String, _ area: Area, _ title: String,
            _ note: String, hoursAgo: Double
        ) -> EscalationRecord {
            let at = now.addingTimeInterval(-hoursAgo * 3600)
            let id = EscalationRecord.id(from: from.id, item: item)
            return EscalationRecord(
                id: id, itemID: item, areaName: area.rawValue, title: title, summary: note, teams: [from.team],
                fromID: from.id, fromName: from.name, toID: "morgan", toName: "Morgan Ellis", escalatedAt: at, isAcknowledged: false,
                thread: [ThreadMessage(id: "\(id)#1", author: .manager(from.name), text: note, date: at)]
            )
        }
        let sam = (id: "sam", name: "Sam Okafor", team: "Payments")
        let dev = (id: "dev", name: "Dev Patel", team: "Mobile")
        return [
            record(sam, "esc-ledger", .people, "Only one person understands the ledger service",
                   "I need a second engineer on this from January.", hoursAgo: 48),
            record(sam, "esc-passkey", .delivery, "Passkey sign-in depends on Mobile team capacity",
                   "Can we agree priority across the two teams?", hoursAgo: 24),
            record(dev, "esc-review", .delivery, "App Store review times are blocking the release train",
                   "Can we get a second person trained to submit builds?", hoursAgo: 30),
        ]
    }
}

/// Keeps escalations and their threads in the local database. Both views use it,
/// so what a manager sends is what the Head of Engineering receives.
struct EscalationStore: Sendable {
    private let database: LocalDatabase
    private let setup: OneTimeSetup

    /// - Parameter seedAt: when to seed the made-up escalations, if the table is empty.
    init(database: LocalDatabase, seedAt: @escaping @Sendable () -> Date = { .now }) {
        self.database = database
        setup = OneTimeSetup {
            try await database.migrate(module: "today", steps: [
                """
                CREATE TABLE escalations (
                    id TEXT PRIMARY KEY, item_id TEXT NOT NULL, area TEXT NOT NULL, title TEXT NOT NULL,
                    summary TEXT NOT NULL, teams TEXT NOT NULL, from_id TEXT NOT NULL, from_name TEXT NOT NULL,
                    to_id TEXT NOT NULL, to_name TEXT NOT NULL, escalated_at REAL NOT NULL, acknowledged INTEGER NOT NULL DEFAULT 0
                )
                """,
                """
                CREATE TABLE escalation_messages (
                    id TEXT PRIMARY KEY, escalation_id TEXT NOT NULL REFERENCES escalations(id),
                    side TEXT NOT NULL, author_name TEXT NOT NULL, text TEXT NOT NULL, created_at REAL NOT NULL
                )
                """,
                "CREATE INDEX escalations_from ON escalations(from_id)",
                "CREATE INDEX escalations_to ON escalations(to_id)",
            ])
            if try await database.query("SELECT id FROM escalations LIMIT 1").isEmpty {
                for record in SampleEscalations.seed(now: seedAt()) {
                    try await Self.insert(record, into: database)
                }
            }
        }
    }

    // MARK: Reading

    func sent(by accountID: String) async throws -> [EscalationRecord] {
        try await records(where: "from_id = ?", [.text(accountID)])
    }

    func received(by accountID: String) async throws -> [EscalationRecord] {
        try await records(where: "to_id = ?", [.text(accountID)])
    }

    func record(id: String) async throws -> EscalationRecord? {
        try await records(where: "id = ?", [.text(id)]).first
    }

    // MARK: Writing

    /// Adds an escalation. One that already exists is left as it is.
    func add(_ record: EscalationRecord) async throws {
        try await setup.run()
        guard try await database.query("SELECT id FROM escalations WHERE id = ?", [.text(record.id)]).isEmpty else { return }
        try await Self.insert(record, into: database)
    }

    func acknowledge(id: String) async throws -> EscalationRecord? {
        try await setup.run()
        try await database.execute("UPDATE escalations SET acknowledged = 1 WHERE id = ?", [.text(id)])
        return try await record(id: id)
    }

    /// Adds a message. A reply from the Head of Engineering also acknowledges the escalation.
    func reply(id: String, as author: ThreadAuthor, text: String, now: Date) async throws -> EscalationRecord? {
        if __SwiftMutator.environment["EscalationStore_RelationalOperatorReplacement_174_19_8176"] != nil {
        try await setup.run()
        guard try await !database.query("SELECT id FROM escalations WHERE id = ?", [.text(id)]).isEmpty else { return nil }
        let (side, name): (String, String) = switch author {
        case .headOfEngineering: ("head", "")
        case .manager(let name): ("manager", name)
        }
        var statements: [(sql: String, parameters: [SQLValue])] = [(
            "INSERT INTO escalation_messages (id, escalation_id, side, author_name, text, created_at) VALUES (?, ?, ?, ?, ?, ?)",
            [.text(UUID().uuidString), .text(id), .text(side), .text(name), .text(text), .date(now)]
        )]
        if author != .headOfEngineering {
            statements.append(("UPDATE escalations SET acknowledged = 1 WHERE id = ?", [.text(id)]))
        }
        try await database.transaction(statements)
        return try await record(id: id)
        } else {
        try await setup.run()
        guard try await !database.query("SELECT id FROM escalations WHERE id = ?", [.text(id)]).isEmpty else { return nil }
        let (side, name): (String, String) = switch author {
        case .headOfEngineering: ("head", "")
        case .manager(let name): ("manager", name)
        }
        var statements: [(sql: String, parameters: [SQLValue])] = [(
            "INSERT INTO escalation_messages (id, escalation_id, side, author_name, text, created_at) VALUES (?, ?, ?, ?, ?, ?)",
            [.text(UUID().uuidString), .text(id), .text(side), .text(name), .text(text), .date(now)]
        )]
        if author == .headOfEngineering {
            statements.append(("UPDATE escalations SET acknowledged = 1 WHERE id = ?", [.text(id)]))
        }
        try await database.transaction(statements)
        return try await record(id: id)
        }
    }

    // MARK: SQL

    private func records(where condition: String, _ parameters: [SQLValue]) async throws -> [EscalationRecord] {
        try await setup.run()
        let rows = try await database.query("SELECT * FROM escalations WHERE \(condition) ORDER BY escalated_at", parameters)
        var records: [EscalationRecord] = []
        for row in rows {
            if __SwiftMutator.environment["EscalationStore_RemoveSideEffects_205_15_10216"] != nil {
            guard let id = row.text("id"), let itemID = row.text("item_id"), let title = row.text("title"),
                  let fromID = row.text("from_id"), let fromName = row.text("from_name"), let toID = row.text("to_id"), let toName = row.text("to_name"),
                  let escalatedAt = row.date("escalated_at") else { continue }
            let messages = try await database.query(
                "SELECT * FROM escalation_messages WHERE escalation_id = ? ORDER BY created_at, rowid", [.text(id)]
            )
            } else {
            guard let id = row.text("id"), let itemID = row.text("item_id"), let title = row.text("title"),
                  let fromID = row.text("from_id"), let fromName = row.text("from_name"), let toID = row.text("to_id"), let toName = row.text("to_name"),
                  let escalatedAt = row.date("escalated_at") else { continue }
            let messages = try await database.query(
                "SELECT * FROM escalation_messages WHERE escalation_id = ? ORDER BY created_at, rowid", [.text(id)]
            )
            records.append(EscalationRecord(
                id: id, itemID: itemID, areaName: row.text("area") ?? "", title: title, summary: row.text("summary") ?? "",
                teams: (row.text("teams") ?? "").split(separator: "\n").map(String.init),
                fromID: fromID, fromName: fromName, toID: toID, toName: toName, escalatedAt: escalatedAt,
                isAcknowledged: row.bool("acknowledged"),
                thread: messages.compactMap { message in
                    if __SwiftMutator.environment["EscalationStore_RelationalOperatorReplacement_201_69_9959"] != nil {
                    guard let messageID = message.text("id"), let date = message.date("created_at") else { return nil }
                    let author: ThreadAuthor = message.text("side") != "head"
                        ? .headOfEngineering : .manager(message.text("author_name") ?? fromName)
                    return ThreadMessage(id: messageID, author: author, text: message.text("text") ?? "", date: date)
                    } else if __SwiftMutator.environment["EscalationStore_SwapTernary_202_97_10065"] != nil {
                    guard let messageID = message.text("id"), let date = message.date("created_at") else { return nil }
                    let author: ThreadAuthor = message.text("side") == "head" ? .manager(message.text("author_name") ?? fromName) :  .headOfEngineering 
                    return ThreadMessage(id: messageID, author: author, text: message.text("text") ?? "", date: date)
                    } else {
                    guard let messageID = message.text("id"), let date = message.date("created_at") else { return nil }
                    let author: ThreadAuthor = message.text("side") == "head"
                        ? .headOfEngineering : .manager(message.text("author_name") ?? fromName)
                    return ThreadMessage(id: messageID, author: author, text: message.text("text") ?? "", date: date)
                    }
                }
            ))
            }
        }
        return records
    }

    private static func insert(_ record: EscalationRecord, into database: LocalDatabase) async throws {
        var statements: [(sql: String, parameters: [SQLValue])] = [(
            """
            INSERT INTO escalations (id, item_id, area, title, summary, teams, from_id, from_name, to_id, to_name, escalated_at, acknowledged)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            [
                .text(record.id), .text(record.itemID), .text(record.areaName), .text(record.title), .text(record.summary),
                .text(record.teams.joined(separator: "\n")), .text(record.fromID), .text(record.fromName), .text(record.toID),
                .text(record.toName), .date(record.escalatedAt), .bool(record.isAcknowledged),
            ]
        )]
        for message in record.thread {
            if __SwiftMutator.environment["EscalationStore_RemoveSideEffects_230_15_11580"] != nil {
            let (side, name): (String, String) = switch message.author {
            case .headOfEngineering: ("head", "")
            case .manager(let name): ("manager", name)
            }
            } else {
            let (side, name): (String, String) = switch message.author {
            case .headOfEngineering: ("head", "")
            case .manager(let name): ("manager", name)
            }
            statements.append((
                "INSERT INTO escalation_messages (id, escalation_id, side, author_name, text, created_at) VALUES (?, ?, ?, ?, ?, ?)",
                [.text(message.id), .text(record.id), .text(side), .text(name), .text(message.text), .date(message.date)]
            ))
            }
        }
        try await database.transaction(statements)
    }
}
fileprivate enum __SwiftMutator {
    static let environment = ProcessInfo.processInfo.environment
}
