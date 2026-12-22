import Foundation
import Testing

@testable import FinanceComponent

private struct FakeRollupRepository: FinanceRollupRepository {
    var fails = false

    func rollup() async throws(FinanceRepositoryError) -> FinanceRollup {
        if fails { throw .unavailable }
        return SampleFinanceRollupData.rollup(now: .now)
    }
}

struct LoadFinanceRollupTests {
    @Test func totalsAreSummedFromTheTeams() async throws {
        let rollup = try await LoadFinanceRollupUseCase(repository: FakeRollupRepository())()
        #expect(rollup.monthToDate == Money(74_200))
        #expect(rollup.forecast == Money(146_900))
        #expect(rollup.budget == Money(140_000))
        #expect(rollup.explainedSpikes == 2)
        #expect(rollup.spikes.count == 3)
    }

    @Test func overallForecastIsFivePercentOver() async throws {
        let rollup = try await LoadFinanceRollupUseCase(repository: FakeRollupRepository())()
        #expect(abs(rollup.difference - 0.0493) < 0.001)
        #expect(rollup.forecastTone == .warn)
        #expect(rollup.spikesTone == .warn)
    }

    @Test func teamsAreListedAlphabeticallyAndNeverRanked() async throws {
        let rollup = try await LoadFinanceRollupUseCase(repository: FakeRollupRepository())()
        #expect(rollup.teams.map(\.team) == ["Data", "Identity", "Mobile", "Payments"])
    }

    @Test func mapsRepositoryErrors() async {
        await #expect(throws: FinanceError.unavailable) { try await LoadFinanceRollupUseCase(repository: FakeRollupRepository(fails: true))() }
    }
}

struct TeamSpendTests {
    @Test func underBudgetIsGoodAndOverNeedsAttention() {
        let under = TeamSpend(team: "t", monthToDate: Money(1), forecast: Money(99), budget: Money(100))
        let over = TeamSpend(team: "t", monthToDate: Money(1), forecast: Money(103), budget: Money(100))
        #expect(under.tone == .good)
        #expect(over.tone == .warn)
        #expect(abs(over.difference - 0.03) < 0.0001)
    }

    @Test func anUnexplainedSpikeIsUrgent() {
        let spike = TeamSpike(id: "s", service: "x", team: "t", date: .now, aboveAverage: 1.55, explanation: .notYet)
        #expect(spike.tone == .bad && !spike.isExplained)
    }

    @Test func noFiguresYetIsZeroPoundsNotACrash() {
        let start = Date(timeIntervalSince1970: 0)
        #expect(CostSeries(firstDay: start, costs: []).yesterday == Money(0))
        #expect(CostSeries(firstDay: start, costs: []).lastDay == start)
        #expect(FinanceRollup(month: start, through: start, teams: [], spikes: []).budget == Money(0))
    }
}
