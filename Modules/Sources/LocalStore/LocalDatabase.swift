import Foundation
import SQLite3

/// A value stored in or read from a column.
public enum SQLValue: Sendable, Equatable {
    case null
    case integer(Int64)
    case real(Double)
    case text(String)

    public static func bool(_ value: Bool) -> SQLValue { .integer(value ? 1 : 0) }
    public static func date(_ value: Date) -> SQLValue { .real(value.timeIntervalSince1970) }
    public static func optionalText(_ value: String?) -> SQLValue { value.map(SQLValue.text) ?? .null }
    public static func optionalDate(_ value: Date?) -> SQLValue { value.map(SQLValue.date) ?? .null }
}

/// One row of a query result, read by column name.
public struct SQLRow: Sendable {
    private let values: [String: SQLValue]

    init(values: [String: SQLValue]) { self.values = values }

    public func text(_ column: String) -> String? {
        if case .text(let text)? = values[column] { text } else { nil }
    }

    public func integer(_ column: String) -> Int64? {
        if case .integer(let value)? = values[column] { value } else { nil }
    }

    public func real(_ column: String) -> Double? {
        switch values[column] {
        case .real(let value)?: value
        case .integer(let value)?: Double(value)
        default: nil
        }
    }

    public func bool(_ column: String) -> Bool { (integer(column) ?? 0) != 0 }
    public func date(_ column: String) -> Date? { real(column).map { Date(timeIntervalSince1970: $0) } }
}

public enum LocalStoreError: Error, Equatable, Sendable {
    /// The database file could not be opened or created.
    case cannotOpen(String)
    /// A statement failed. The message is SQLite's own, for the developer.
    case statementFailed(String)
}

/// A small SQLite database on this Mac. Each component keeps its own tables in
/// it and brings its own migrations, so no component knows another's schema.
///
/// This is a test-bed store. It holds the app's own records (accounts,
/// escalations, actions) and, later, measurements. It doesn't copy data from
/// other systems.
public actor LocalDatabase {
    // Only the actor touches it, and deinit runs when nothing else can.
    private nonisolated(unsafe) let handle: OpaquePointer

    /// Opens the database at `url`, creating the file and its folder if needed.
    public init(url: URL) throws(LocalStoreError) {
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        handle = try Self.open(path: url.path)
    }

    /// A database that disappears when it is released. For tests and previews.
    public init(inMemory: Void = ()) throws(LocalStoreError) {
        handle = try Self.open(path: ":memory:")
    }

    deinit { sqlite3_close(handle) }

    private static func open(path: String) throws(LocalStoreError) -> OpaquePointer {
        var handle: OpaquePointer?
        guard sqlite3_open_v2(path, &handle, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE | SQLITE_OPEN_FULLMUTEX, nil) == SQLITE_OK,
              let handle else {
            let message = handle.map { String(cString: sqlite3_errmsg($0)) } ?? "out of memory"
            if let handle { sqlite3_close(handle) }
            throw .cannotOpen(message)
        }
        sqlite3_exec(handle, "PRAGMA foreign_keys = ON; PRAGMA journal_mode = WAL;", nil, nil, nil)
        return handle
    }

    /// Where the app keeps its database.
    public static var defaultURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appending(path: "EM Hub", directoryHint: .isDirectory)
            .appending(path: "emhub.sqlite", directoryHint: .notDirectory)
    }

    /// Deletes a database file and the files SQLite keeps beside it. Nothing
    /// happens for a file that is not there. Close the database first, by
    /// letting go of every reference to it.
    public static func deleteFiles(at url: URL) throws {
        for suffix in ["", "-wal", "-shm", "-journal"] {
            let file = URL(fileURLWithPath: url.path + suffix)
            if FileManager.default.fileExists(atPath: file.path) {
                try FileManager.default.removeItem(at: file)
            }
        }
    }

    // MARK: Migrations

    /// Brings a component's tables up to date. `steps` is that component's whole
    /// history in order. Steps already applied are skipped, so this is safe to
    /// call every launch. Add new steps to the end; never edit an applied one.
    public func migrate(module: String, steps: [String]) throws(LocalStoreError) {
        try run("CREATE TABLE IF NOT EXISTS schema_versions (module TEXT PRIMARY KEY, version INTEGER NOT NULL)")
        let applied = try rows("SELECT version FROM schema_versions WHERE module = ?", [.text(module)])
            .first?.integer("version").map(Int.init) ?? 0
        guard applied < steps.count else { return }
        try run("BEGIN")
        do {
            for step in steps[applied...] { try run(step) }
            try run("INSERT OR REPLACE INTO schema_versions (module, version) VALUES (?, ?)", [.text(module), .integer(Int64(steps.count))])
            try run("COMMIT")
        } catch {
            try? run("ROLLBACK")
            throw error
        }
    }

    // MARK: Statements

    /// Runs a statement that changes data.
    public func execute(_ sql: String, _ parameters: [SQLValue] = []) throws(LocalStoreError) {
        try run(sql, parameters)
    }

    /// Runs a query and returns its rows.
    public func query(_ sql: String, _ parameters: [SQLValue] = []) throws(LocalStoreError) -> [SQLRow] {
        try rows(sql, parameters)
    }

    /// Runs several statements as one: all of them happen, or none do.
    public func transaction(_ statements: [(sql: String, parameters: [SQLValue])]) throws(LocalStoreError) {
        try run("BEGIN")
        do {
            for statement in statements { try run(statement.sql, statement.parameters) }
            try run("COMMIT")
        } catch {
            try? run("ROLLBACK")
            throw error
        }
    }

    // MARK: SQLite

    private func run(_ sql: String, _ parameters: [SQLValue] = []) throws(LocalStoreError) {
        if parameters.isEmpty {
            guard sqlite3_exec(handle, sql, nil, nil, nil) == SQLITE_OK else { throw failure() }
            return
        }
        let statement = try prepare(sql, parameters)
        defer { sqlite3_finalize(statement) }
        let result = sqlite3_step(statement)
        guard result == SQLITE_DONE || result == SQLITE_ROW else { throw failure() }
    }

    private func rows(_ sql: String, _ parameters: [SQLValue]) throws(LocalStoreError) -> [SQLRow] {
        let statement = try prepare(sql, parameters)
        defer { sqlite3_finalize(statement) }
        var result: [SQLRow] = []
        while true {
            switch sqlite3_step(statement) {
            case SQLITE_ROW:
                var values: [String: SQLValue] = [:]
                for index in 0..<sqlite3_column_count(statement) {
                    let name = String(cString: sqlite3_column_name(statement, index))
                    switch sqlite3_column_type(statement, index) {
                    case SQLITE_INTEGER: values[name] = .integer(sqlite3_column_int64(statement, index))
                    case SQLITE_FLOAT: values[name] = .real(sqlite3_column_double(statement, index))
                    case SQLITE_TEXT: values[name] = .text(String(cString: sqlite3_column_text(statement, index)))
                    default: values[name] = .null
                    }
                }
                result.append(SQLRow(values: values))
            case SQLITE_DONE:
                return result
            default:
                throw failure()
            }
        }
    }

    private func prepare(_ sql: String, _ parameters: [SQLValue]) throws(LocalStoreError) -> OpaquePointer {
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(handle, sql, -1, &statement, nil) == SQLITE_OK, let statement else { throw failure() }
        let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
        for (offset, value) in parameters.enumerated() {
            let index = Int32(offset + 1)
            let result: Int32
            switch value {
            case .null: result = sqlite3_bind_null(statement, index)
            case .integer(let value): result = sqlite3_bind_int64(statement, index, value)
            case .real(let value): result = sqlite3_bind_double(statement, index, value)
            case .text(let value): result = sqlite3_bind_text(statement, index, value, -1, transient)
            }
            guard result == SQLITE_OK else {
                sqlite3_finalize(statement)
                throw failure()
            }
        }
        return statement
    }

    private func failure() -> LocalStoreError {
        .statementFailed(String(cString: sqlite3_errmsg(handle)))
    }
}
