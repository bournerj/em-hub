import EngineeringComponent
import Foundation
import Testing

@testable import EngineeringUI

private struct StubLoadRollup: LoadEngineeringRollup {
    var result: Result<EngineeringRollup, EngineeringError>

    func callAsFunction() async throws(EngineeringError) -> EngineeringRollup { try result.get() }
}

private let rollup = EngineeringRollup(metrics: [], teams: [], techDebt: [])

@MainActor
struct EngineeringRollupViewModelTests {
    @Test func startsLoadingThenShowsTheRollup() async {
        let viewModel = RealEngineeringRollupViewModel(loadEngineeringRollup: StubLoadRollup(result: .success(rollup)))
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(rollup))
    }

    @Test func showsAFailure() async {
        let viewModel = RealEngineeringRollupViewModel(loadEngineeringRollup: StubLoadRollup(result: .failure(.unavailable)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }
}

struct EngineeringRollupTextTests {
    @Test func cellsShowTheChangeInBrackets() {
        #expect(TeamMetric(measure: .days(3.8), change: 0.5, tone: .warn).text == "3.8 days (+0.5)")
        #expect(TeamMetric(measure: .perDay(1.1), change: 0, tone: .neutral).text.hasSuffix("(0)"))
        #expect(TeamMetric(measure: .score(66), change: 1, tone: .neutral).text == "66 (+1)")
    }

    @Test func deadlinesAreWorded() {
        #expect(TechDebtDeadline.beforeMigrationEnds.text == "Before migration ends")
        let june = Calendar.current.date(from: DateComponents(year: 2027, month: 6, day: 1))!
        #expect(TechDebtDeadline.by(june).text == "June")
    }
}
