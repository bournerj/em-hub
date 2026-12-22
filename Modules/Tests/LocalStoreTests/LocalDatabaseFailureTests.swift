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
}
