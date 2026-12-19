import Foundation
import Testing

@testable import LocalStore

struct LocalDatabaseTests {
    @Test func storesAndReadsEveryKindOfValue() async throws {
        let database = try LocalDatabase()
        try await database.migrate(module: "t", steps: ["CREATE TABLE t (a TEXT, b INTEGER, c REAL, d TEXT)"])
        try await database.execute("INSERT INTO t VALUES (?, ?, ?, ?)", [.text("x"), .bool(true), .date(Date(timeIntervalSince1970: 5)), .null])
        let row = try #require(await database.query("SELECT * FROM t").first)
        #expect(row.text("a") == "x" && row.bool("b") && row.date("c") == Date(timeIntervalSince1970: 5) && row.text("d") == nil)
    }

    @Test func migrationsRunOnceAndOnlyTheNewStepsRunLater() async throws {
        let database = try LocalDatabase()
        try await database.migrate(module: "t", steps: ["CREATE TABLE t (a TEXT)", "INSERT INTO t VALUES ('one')"])
        try await database.migrate(module: "t", steps: ["CREATE TABLE t (a TEXT)", "INSERT INTO t VALUES ('one')"])
        try await database.migrate(module: "t", steps: ["CREATE TABLE t (a TEXT)", "INSERT INTO t VALUES ('one')", "INSERT INTO t VALUES ('two')"])
        #expect(try await database.query("SELECT a FROM t ORDER BY a").compactMap { $0.text("a") } == ["one", "two"])
    }

    @Test func aFailingMigrationChangesNothing() async throws {
        let database = try LocalDatabase()
        await #expect(throws: LocalStoreError.self) {
            try await database.migrate(module: "t", steps: ["CREATE TABLE t (a TEXT)", "NOT SQL"])
        }
        // The table from the first step was rolled back too.
        try await database.migrate(module: "t", steps: ["CREATE TABLE t (a TEXT)"])
    }

    @Test func modulesKeepSeparateVersions() async throws {
        let database = try LocalDatabase()
        try await database.migrate(module: "a", steps: ["CREATE TABLE a (x TEXT)"])
        try await database.migrate(module: "b", steps: ["CREATE TABLE b (x TEXT)"])
        try await database.execute("INSERT INTO a VALUES ('1')")
        try await database.execute("INSERT INTO b VALUES ('2')")
    }

    @Test func aTransactionHappensAllOrNothing() async throws {
        let database = try LocalDatabase()
        try await database.migrate(module: "t", steps: ["CREATE TABLE t (a TEXT PRIMARY KEY)"])
        await #expect(throws: LocalStoreError.self) {
            try await database.transaction([("INSERT INTO t VALUES (?)", [.text("x")]), ("INSERT INTO t VALUES (?)", [.text("x")])])
        }
        #expect(try await database.query("SELECT * FROM t").isEmpty)
    }

    @Test func aFileKeepsItsDataBetweenOpens() async throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "em-hub-\(UUID().uuidString)", directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "db.sqlite")
        let first = try LocalDatabase(url: url)
        try await first.migrate(module: "t", steps: ["CREATE TABLE t (a TEXT)"])
        try await first.execute("INSERT INTO t VALUES ('kept')")
        let second = try LocalDatabase(url: url)
        #expect(try await second.query("SELECT a FROM t").first?.text("a") == "kept")
    }

    @Test func oneTimeSetupRunsOnceForManyCallers() async throws {
        let counter = Counter()
        let setup = OneTimeSetup { await counter.increment() }
        try await withThrowingTaskGroup(of: Void.self) { group in
            for _ in 0..<5 { group.addTask { try await setup.run() } }
            try await group.waitForAll()
        }
        #expect(await counter.value == 1)
    }
}

private actor Counter {
    private(set) var value = 0
    func increment() { value += 1 }
}

struct DeleteFilesTests {
    @Test func removesTheDatabaseAndItsCompanionFilesAndIgnoresMissingOnes() async throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "em-hub-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "db.sqlite")
        do {
            let database = try LocalDatabase(url: url)
            try await database.execute("CREATE TABLE t (a INTEGER)")
        }
        FileManager.default.createFile(atPath: url.path + "-wal", contents: Data())
        try LocalDatabase.deleteFiles(at: url)
        #expect(!FileManager.default.fileExists(atPath: url.path))
        #expect(!FileManager.default.fileExists(atPath: url.path + "-wal"))
        try LocalDatabase.deleteFiles(at: url)
        let reopened = try LocalDatabase(url: url)
        #expect(try await reopened.query("SELECT name FROM sqlite_master WHERE name = 't'").isEmpty)
    }
}
