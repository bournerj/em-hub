import FinanceComponent
import Foundation
import Testing

@testable import FinanceUI

private struct StubLoadRollup: LoadFinanceRollup {
    var result: Result<FinanceRollup, FinanceError>

    func callAsFunction() async throws(FinanceError) -> FinanceRollup { try result.get() }
}

private let rollup = FinanceRollup(month: .now, through: .now, teams: [], spikes: [])

@MainActor
struct FinanceRollupViewModelTests {
    @Test func startsLoadingThenShowsTheRollup() async {
        let viewModel = RealFinanceRollupViewModel(loadFinanceRollup: StubLoadRollup(result: .success(rollup)))
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(rollup))
    }

    @Test func showsAFailure() async {
        let viewModel = RealFinanceRollupViewModel(loadFinanceRollup: StubLoadRollup(result: .failure(.unavailable)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }
}

struct FinanceRollupTextTests {
    @Test func differencesReadLikeTheDesign() {
        let over = TeamSpend(team: "t", monthToDate: Money(1), forecast: Money(103), budget: Money(100))
        let under = TeamSpend(team: "t", monthToDate: Money(1), forecast: Money(99), budget: Money(100))
        let level = TeamSpend(team: "t", monthToDate: Money(1), forecast: Money(100), budget: Money(100))
        #expect(over.differenceText == "3% over")
        #expect(under.differenceText == "1% under")
        #expect(level.differenceText == "On budget")
    }

    @Test func spikesReadLikeTheDesign() {
        let spike = TeamSpike(id: "s", service: "ledger-service", team: "Payments", date: .now, aboveAverage: 1.55, explanation: .notYet)
        #expect(spike.aboveAverageText == "+155%")
        #expect(spike.explanationText == "Not yet")
        #expect(spike.title.hasPrefix("ledger-service, "))
        let explained = TeamSpike(id: "e", service: "x", team: "t", date: .now, aboveAverage: 0.6, explanation: .reason("Backfill"))
        #expect(explained.explanationText == "Backfill")
    }

    @Test func figuresAreWorded() {
        let sample = FinanceRollup(
            month: .now, through: .now,
            teams: [TeamSpend(team: "t", monthToDate: Money(100), forecast: Money(105), budget: Money(100))],
            spikes: [TeamSpike(id: "s", service: "x", team: "t", date: .now, aboveAverage: 1, explanation: .reason("r"))]
        )
        #expect(sample.note(for: .forecast) == "5% over budget")
        #expect(sample.note(for: .spikes) == "1 explained")
        #expect(sample.value(for: .spikes) == "1")
    }
}
