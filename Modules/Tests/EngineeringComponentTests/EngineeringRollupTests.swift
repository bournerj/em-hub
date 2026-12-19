import Foundation
import Testing

@testable import EngineeringComponent

private struct FakeRollupRepository: EngineeringRollupRepository {
    var fails = false

    func rollup() async throws(EngineeringRepositoryError) -> EngineeringRollup {
        if fails { throw .unavailable }
        return SampleEngineeringRollupData.rollup(now: .now)
    }
}

struct LoadEngineeringRollupTests {
    @Test func carriesFiguresTeamsAndTechDebt() async throws {
        let rollup = try await LoadEngineeringRollupUseCase(repository: FakeRollupRepository())()
        #expect(rollup.metrics.map(\.kind) == [.leadTime, .deploymentFrequency, .changeFailureRate, .recoveryTime, .dxiSurvey])
        #expect(rollup.teams.map(\.team) == ["Data", "Identity", "Mobile", "Payments"])
        #expect(rollup.techDebt.count == 3)
        #expect(rollup.teams.allSatisfy { $0.metrics.count == 5 })
    }

    @Test func teamsAreListedAlphabeticallyAndNeverRanked() async throws {
        let rollup = try await LoadEngineeringRollupUseCase(repository: FakeRollupRepository())()
        #expect(rollup.teams.map(\.team) == rollup.teams.map(\.team).sorted())
    }

    @Test func techDebtDeadlinesFallInTheNextOccurrence() async throws {
        let rollup = try await LoadEngineeringRollupUseCase(repository: FakeRollupRepository())()
        for item in rollup.techDebt {
            if case .by(let date) = item.deadline { #expect(date >= Calendar.current.startOfDay(for: .now)) }
        }
    }

    @Test func mapsRepositoryErrors() async {
        await #expect(throws: EngineeringError.unavailable) {
            try await LoadEngineeringRollupUseCase(repository: FakeRollupRepository(fails: true))()
        }
    }
}

struct TechDebtDeadlineTests {
    @Test func theMigrationDeadlineIsUrgentAndDatesNeedAttention() {
        #expect(TechDebtDeadline.beforeMigrationEnds.tone == .bad)
        #expect(TechDebtDeadline.by(.now).tone == .warn)
    }
}
