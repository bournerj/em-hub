import Foundation
import LocalStore
import Testing

@testable import RisksComponent

private let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!
private let payments = RisksAudience.engineeringManager(team: "Payments")
private let identity = RisksAudience.engineeringManager(team: "Identity")

private func repository(_ database: LocalDatabase? = nil, now: Date = december17) -> LocalRisksRepository {
    LocalRisksRepository(database: database ?? (try! LocalDatabase()), delay: .zero, now: { now })
}

/// A repository whose writes work but whose reads fail, to check errors are mapped.
private struct FailingRisksRepository: RisksRepository {
    func risks() async throws(RisksRepositoryError) -> [Risk] { throw .unavailable }
    func decisions() async throws(RisksRepositoryError) -> [Decision] { throw .unavailable }
    func risk(id: String) async throws(RisksRepositoryError) -> Risk? { throw .unavailable }
    func setLevel(id: String, level: RiskLevel) async throws(RisksRepositoryError) { throw .unavailable }
    func addMitigation(id: String, step: String) async throws(RisksRepositoryError) { throw .unavailable }
    func acknowledge(id: String) async throws(RisksRepositoryError) { throw .unavailable }
}

struct ChangeRiskLevelTests {
    @Test func managerChangesTheirTeamsRisk() async throws {
        let repository = repository()
        try await ChangeRiskLevelUseCase(repository: repository, audience: payments)(id: "risk-holiday", to: .high)
        #expect(try await repository.risk(id: "risk-holiday")?.level == .high)
    }

    @Test func theChangeIsReflectedWhenTheScreenLoadsAgain() async throws {
        let repository = repository()
        try await ChangeRiskLevelUseCase(repository: repository, audience: payments)(id: "risk-holiday", to: .high)
        let overview = try await LoadRisksUseCase(repository: repository, audience: payments)()
        #expect(overview.risks.first { $0.id == "risk-holiday" }?.level == .high)
    }

    @Test func managerCannotChangeAnotherTeamsRisk() async throws {
        let repository = repository()
        await #expect(throws: RisksError.notFound) {
            try await ChangeRiskLevelUseCase(repository: repository, audience: payments)(id: "risk-identity-vendor", to: .low)
        }
        #expect(try await repository.risk(id: "risk-identity-vendor")?.level == .high)
    }

    @Test func aRiskAffectingTwoTeamsCanBeChangedByEither() async throws {
        let repository = repository()
        try await ChangeRiskLevelUseCase(repository: repository, audience: payments)(id: "risk-passkey", to: .low)
        #expect(try await repository.risk(id: "risk-passkey")?.level == .low)
        let mobile = RisksAudience.engineeringManager(team: "Mobile")
        try await ChangeRiskLevelUseCase(repository: repository, audience: mobile)(id: "risk-passkey", to: .high)
        #expect(try await repository.risk(id: "risk-passkey")?.level == .high)
    }

    @Test func headOfEngineeringCannotChangeALevel() async throws {
        let repository = repository()
        await #expect(throws: RisksError.notAllowed) {
            try await ChangeRiskLevelUseCase(repository: repository, audience: .headOfEngineering)(id: "risk-ledger", to: .low)
        }
        #expect(try await repository.risk(id: "risk-ledger")?.level == .high)
    }

    @Test func anUnknownRiskIsNotFound() async {
        await #expect(throws: RisksError.notFound) {
            try await ChangeRiskLevelUseCase(repository: repository(), audience: payments)(id: "nope", to: .low)
        }
    }

    @Test func mapsRepositoryErrors() async {
        await #expect(throws: RisksError.unavailable) {
            try await ChangeRiskLevelUseCase(repository: FailingRisksRepository(), audience: payments)(id: "x", to: .low)
        }
    }
}

struct AddRiskMitigationTests {
    @Test func addsAStepAtTheEnd() async throws {
        let repository = repository()
        try await AddRiskMitigationUseCase(repository: repository, audience: payments)(id: "risk-ledger", step: "Review with Tom")
        #expect(try await repository.risk(id: "risk-ledger")?.mitigation == [
            "Pair a second engineer from January", "Write the ledger runbook", "Review with Tom",
        ])
    }

    @Test func addsToARiskWithNoStepsYet() async throws {
        let repository = repository()
        try await AddRiskMitigationUseCase(repository: repository, audience: identity)(id: "risk-identity-vendor", step: "Ask for a quote")
        #expect(try await repository.risk(id: "risk-identity-vendor")?.mitigation == ["Ask for a quote"])
    }

    @Test func trimsTheStep() async throws {
        let repository = repository()
        try await AddRiskMitigationUseCase(repository: repository, audience: identity)(id: "risk-identity-vendor", step: "  Ask for a quote \n")
        #expect(try await repository.risk(id: "risk-identity-vendor")?.mitigation == ["Ask for a quote"])
    }

    @Test func refusesAnEmptyStep() async throws {
        let repository = repository()
        for step in ["", "   ", "\n\t"] {
            await #expect(throws: RisksError.invalid) {
                try await AddRiskMitigationUseCase(repository: repository, audience: payments)(id: "risk-ledger", step: step)
            }
        }
        #expect(try await repository.risk(id: "risk-ledger")?.mitigation.count == 2)
    }

    @Test func managerCannotAddToAnotherTeamsRisk() async {
        await #expect(throws: RisksError.notFound) {
            try await AddRiskMitigationUseCase(repository: repository(), audience: payments)(id: "risk-identity-vendor", step: "x")
        }
    }

    @Test func headOfEngineeringCannotAddAStep() async {
        await #expect(throws: RisksError.notAllowed) {
            try await AddRiskMitigationUseCase(repository: repository(), audience: .headOfEngineering)(id: "risk-ledger", step: "x")
        }
    }

    @Test func mapsRepositoryErrors() async {
        await #expect(throws: RisksError.unavailable) {
            try await AddRiskMitigationUseCase(repository: FailingRisksRepository(), audience: payments)(id: "x", step: "y")
        }
    }
}

struct AcknowledgeRiskTests {
    @Test func headOfEngineeringAcknowledgesASharedRisk() async throws {
        let repository = repository()
        try await AcknowledgeRiskUseCase(repository: repository, audience: .headOfEngineering)(id: "risk-identity-oncall")
        #expect(try await repository.risk(id: "risk-identity-oncall")?.acknowledged == december17)
    }

    @Test func acknowledgingAgainKeepsTheFirstDate() async throws {
        let database = try LocalDatabase()
        try await AcknowledgeRiskUseCase(repository: repository(database), audience: .headOfEngineering)(id: "risk-identity-oncall")
        let later = repository(database, now: december17 + 86400)
        try await AcknowledgeRiskUseCase(repository: later, audience: .headOfEngineering)(id: "risk-identity-oncall")
        #expect(try await later.risk(id: "risk-identity-oncall")?.acknowledged == december17)
    }

    @Test func aRiskAlreadyAcknowledgedInTheSampleKeepsItsDate() async throws {
        let repository = repository()
        let before = try await repository.risk(id: "risk-ledger")?.acknowledged
        try await AcknowledgeRiskUseCase(repository: repository, audience: .headOfEngineering)(id: "risk-ledger")
        #expect(before != nil)
        #expect(try await repository.risk(id: "risk-ledger")?.acknowledged == before)
    }

    @Test func aTeamOnlyRiskIsNotFoundForTheHead() async throws {
        let repository = repository()
        await #expect(throws: RisksError.notFound) {
            try await AcknowledgeRiskUseCase(repository: repository, audience: .headOfEngineering)(id: "risk-postgres")
        }
        #expect(try await repository.risk(id: "risk-postgres")?.acknowledged == nil)
    }

    @Test func managerCannotAcknowledge() async {
        await #expect(throws: RisksError.notAllowed) {
            try await AcknowledgeRiskUseCase(repository: repository(), audience: payments)(id: "risk-ledger")
        }
    }

    @Test func anUnknownRiskIsNotFound() async {
        await #expect(throws: RisksError.notFound) {
            try await AcknowledgeRiskUseCase(repository: repository(), audience: .headOfEngineering)(id: "nope")
        }
    }

    @Test func mapsRepositoryErrors() async {
        await #expect(throws: RisksError.unavailable) {
            try await AcknowledgeRiskUseCase(repository: FailingRisksRepository(), audience: .headOfEngineering)(id: "x")
        }
    }
}

struct EditRepositoryTests {
    @Test func changesSurviveReopeningTheDatabaseFile() async throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "em-hub-\(UUID().uuidString)", directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "db.sqlite")
        let first = repository(try LocalDatabase(url: url))
        try await first.setLevel(id: "risk-holiday", level: .high)
        try await first.addMitigation(id: "risk-holiday", step: "Agree cover")
        try await first.acknowledge(id: "risk-holiday")
        let reopened = try await repository(try LocalDatabase(url: url)).risk(id: "risk-holiday")
        #expect(reopened?.level == .high)
        #expect(reopened?.mitigation.last == "Agree cover")
        #expect(reopened?.acknowledged == december17)
    }

    @Test func editingAnUnknownRiskIsNotFound() async {
        let repository = repository()
        await #expect(throws: RisksRepositoryError.notFound) { try await repository.setLevel(id: "nope", level: .low) }
        await #expect(throws: RisksRepositoryError.notFound) { try await repository.addMitigation(id: "nope", step: "x") }
        await #expect(throws: RisksRepositoryError.notFound) { try await repository.acknowledge(id: "nope") }
    }

    @Test func oneRisksChangeLeavesTheOthersAlone() async throws {
        let repository = repository()
        let before = try await repository.risk(id: "risk-postgres")
        try await repository.setLevel(id: "risk-holiday", level: .high)
        #expect(try await repository.risk(id: "risk-postgres") == before)
    }
}
