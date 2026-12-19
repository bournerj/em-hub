import FinanceComponent
import Foundation
import Testing

@testable import FinanceUI

private struct StubLoadFinance: LoadFinance {
    var result: Result<FinanceOverview, FinanceError>

    func callAsFunction() async throws(FinanceError) -> FinanceOverview {
        try result.get()
    }
}

private struct StubLoadServiceRecord: LoadServiceRecord {
    var result: Result<ServiceRecord, FinanceError>

    func callAsFunction(id: String) async throws(FinanceError) -> ServiceRecord {
        try result.get()
    }
}

private let series = CostSeries(firstDay: .distantPast, costs: [1])
private let overview = FinanceOverview(month: .distantPast, metrics: [], series: series, services: [], licences: [])

@MainActor
struct FinanceViewModelTests {
    @Test func startsLoadingThenShowsTheOverview() async {
        let viewModel = RealFinanceViewModel(loadFinance: StubLoadFinance(result: .success(overview)))
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func showsAFailure() async {
        let viewModel = RealFinanceViewModel(loadFinance: StubLoadFinance(result: .failure(.unavailable)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }

    @Test func loadingTwiceDoesNotGoBackToLoading() async {
        let viewModel = RealFinanceViewModel(loadFinance: StubLoadFinance(result: .success(overview)))
        await viewModel.load()
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func aMissingServiceIsNotFound() async {
        let viewModel = RealServiceRecordViewModel(id: "x", loadServiceRecord: StubLoadServiceRecord(result: .failure(.notFound)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.notFound))
    }
}
