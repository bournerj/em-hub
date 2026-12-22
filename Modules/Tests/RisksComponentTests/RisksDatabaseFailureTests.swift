import LocalStore
import Testing

@testable import RisksComponent

struct RisksDatabaseFailureTests {
    @Test func everyCallSaysTheLogIsUnavailable() async throws {
        let database = try LocalDatabase()
        let repository = LocalRisksRepository(database: database, delay: .zero)
        let id = try #require(try await repository.risks().first).id
        try await database.execute("DROP TABLE risks")
        await #expect(throws: RisksRepositoryError.unavailable) { try await repository.risks() }
        await #expect(throws: RisksRepositoryError.unavailable) { try await repository.risk(id: id) }
        await #expect(throws: RisksRepositoryError.unavailable) { try await repository.setLevel(id: id, level: .high) }
        await #expect(throws: RisksRepositoryError.unavailable) { try await repository.addMitigation(id: id, step: "x") }
        await #expect(throws: RisksRepositoryError.unavailable) { try await repository.acknowledge(id: id) }
    }

    @Test func theAppsAssemblerKeepsChangesInTheDatabaseItIsGiven() async throws {
        let database = try LocalDatabase()
        func assembler() -> RisksComponentAssembler {
            RisksComponentAssembler(source: .local(database, delay: .zero), audience: .engineeringManager(team: "Payments"))
        }
        let risk = try #require(try await assembler().loadRisks().risks.first { $0.level != .low })
        _ = try await assembler().changeRiskLevel(id: risk.id, to: .low)
        #expect(try await assembler().loadRisks().risks.first { $0.id == risk.id }?.level == .low)
    }

    @Test func aListThatCannotBeReadIsEmptyAndTheRiskIsKept() async throws {
        let database = try LocalDatabase()
        let repository = LocalRisksRepository(database: database, delay: .zero)
        let id = try #require(try await repository.risks().first).id
        try await database.execute("UPDATE risks SET mitigation = 'not json' WHERE id = ?", [.text(id)])
        #expect(try await repository.risk(id: id)?.mitigation == [])
    }
}
