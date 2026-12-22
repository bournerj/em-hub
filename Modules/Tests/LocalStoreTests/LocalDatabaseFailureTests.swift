import Foundation
import Testing

@testable import LocalStore

struct LocalDatabaseFailureTests {
    @Test func aFolderCannotBeOpenedAsADatabase() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "em-hub-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        #expect { try LocalDatabase(url: folder) } throws: { error in
            guard case .cannotOpen(let reason)? = error as? LocalStoreError else { return false }
            return !reason.isEmpty
        }
    }

    /// Only the address is checked. Nothing here opens the app's real database.
    @Test func theAppKeepsItsDatabaseInItsOwnSupportFolder() throws {
        let url = try #require(LocalDatabase.defaultURL)
        #expect(url.path.hasSuffix("Application Support/EM Hub/emhub.sqlite"))
    }

    @Test func aQueryThatFailsPartWayThroughThrows() async throws {
        let database = try LocalDatabase()
        await #expect(throws: LocalStoreError.self) { try await database.query("SELECT abs(?)", [.integer(.min)]) }
        await #expect(throws: LocalStoreError.self) { try await database.execute("SELECT abs(?)", [.integer(.min)]) }
    }

    @Test func moreValuesThanTheStatementTakesThrows() async throws {
        let database = try LocalDatabase()
        await #expect(throws: LocalStoreError.self) { try await database.query("SELECT ?", [.text("a"), .text("b")]) }
        #expect(try await database.query("SELECT ? AS a", [.text("a")]).first?.text("a") == "a")
    }

    @Test func aMissingValueReadsAsFalse() async throws {
        let row = try #require(try await LocalDatabase().query("SELECT NULL AS a, 1 AS b").first)
        #expect(!row.bool("a") && row.bool("b") && !row.bool("nowhere"))
    }

    /// A statement left open stops SQLite closing the file, and then resetting the
    /// app would delete a file that is still in use.
    @Test func aStatementThatCannotBeFilledInDoesNotKeepTheFileOpen() async throws {
        let name = "em-hub-\(UUID().uuidString)"
        let folder = FileManager.default.temporaryDirectory.appending(path: name, directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: folder) }

        /// Whether this process has any file in the folder open.
        func isOpen() -> Bool {
            (0..<getdtablesize()).contains { descriptor in
                var path = [CChar](repeating: 0, count: Int(MAXPATHLEN))
                guard fcntl(descriptor, F_GETPATH, &path) != -1 else { return false }
                return path.withUnsafeBufferPointer { String(cString: $0.baseAddress!) }.contains(name)
            }
        }

        func useAndLetGo() async throws {
            let database = try LocalDatabase(url: folder.appending(path: "db.sqlite"))
            try await database.execute("CREATE TABLE t (a TEXT)")
            await #expect(throws: LocalStoreError.self) {
                try await database.execute("INSERT INTO t VALUES (?)", [.text("one"), .text("one too many")])
            }
            #expect(isOpen())
        }
        try await useAndLetGo()
        #expect(!isOpen())
    }
}
