import Foundation
import RisksComponent
import Testing

@testable import RisksUI

private struct StubLoadRisks: LoadRisks {
    var result: Result<RisksOverview, RisksError>

    func callAsFunction() async throws(RisksError) -> RisksOverview {
        try result.get()
    }
}

private let risk = Risk(
    id: "r1", title: "Title", summary: "s", level: .high, owner: "o", teams: ["Payments"], sharing: .escalated,
    raised: .distantPast, review: .distantPast, reviewIn: .seconds(86400), service: nil, mitigation: [], acknowledged: nil
)
private let overview = RisksOverview(audience: .engineeringManager(team: "Payments"), risks: [risk], decisions: [])

@MainActor
struct RisksViewModelTests {
    @Test func startsLoadingThenShowsTheOverview() async {
        let viewModel = RealRisksViewModel(loadRisks: StubLoadRisks(result: .success(overview)))
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func showsAFailure() async {
        let viewModel = RealRisksViewModel(loadRisks: StubLoadRisks(result: .failure(.unavailable)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }

    @Test func loadingTwiceDoesNotGoBackToLoading() async {
        let viewModel = RealRisksViewModel(loadRisks: StubLoadRisks(result: .success(overview)))
        await viewModel.load()
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func selectingARiskOpensItsPanelAndNilClosesIt() async {
        let viewModel = RealRisksViewModel(loadRisks: StubLoadRisks(result: .success(overview)))
        await viewModel.load()
        viewModel.select(riskID: "r1")
        #expect(viewModel.selectedRisk == risk)
        viewModel.select(riskID: nil)
        #expect(viewModel.selectedRisk == nil)
    }
}
