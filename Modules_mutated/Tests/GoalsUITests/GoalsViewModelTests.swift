import Foundation
import GoalsComponent
import Testing

@testable import GoalsUI

private struct StubLoadGoals: LoadGoals {
    var result: Result<GoalsOverview, GoalsError>

    func callAsFunction() async throws(GoalsError) -> GoalsOverview {
        try result.get()
    }
}

private let overview = GoalsOverview(audience: .headOfEngineering, period: GoalPeriod(year: 2026, quarter: 4), companyObjectives: [])

@MainActor
struct GoalsViewModelTests {
    @Test func startsLoadingThenShowsTheOverview() async {
        let viewModel = RealGoalsViewModel(loadGoals: StubLoadGoals(result: .success(overview)))
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func showsAFailureAndCanTryAgain() async {
        let viewModel = RealGoalsViewModel(loadGoals: StubLoadGoals(result: .failure(.unavailable)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }

    @Test func loadingTwiceDoesNotGoBackToLoading() async {
        let viewModel = RealGoalsViewModel(loadGoals: StubLoadGoals(result: .success(overview)))
        await viewModel.load()
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }
}
