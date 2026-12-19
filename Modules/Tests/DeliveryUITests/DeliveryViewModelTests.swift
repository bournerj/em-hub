import DeliveryComponent
import Foundation
import Testing

@testable import DeliveryUI

private struct StubLoadDelivery: LoadDelivery {
    var result: Result<DeliveryOverview, DeliveryError>

    func callAsFunction() async throws(DeliveryError) -> DeliveryOverview {
        try result.get()
    }
}

private let item = WorkItem(id: "w1", key: "PAY-1", title: "Title", status: .todo, owner: "o", points: 1)
private let overview = DeliveryOverview(
    sprint: Sprint(number: 24, day: 8, length: 10), metrics: [], items: [item], milestones: [], dependencies: []
)

@MainActor
struct DeliveryViewModelTests {
    @Test func startsLoadingThenShowsTheOverview() async {
        let viewModel = RealDeliveryViewModel(loadDelivery: StubLoadDelivery(result: .success(overview)))
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func showsAFailure() async {
        let viewModel = RealDeliveryViewModel(loadDelivery: StubLoadDelivery(result: .failure(.unavailable)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }

    @Test func loadingTwiceDoesNotGoBackToLoading() async {
        let viewModel = RealDeliveryViewModel(loadDelivery: StubLoadDelivery(result: .success(overview)))
        await viewModel.load()
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func selectingAnItemOpensItsPanelAndNilClosesIt() async {
        let viewModel = RealDeliveryViewModel(loadDelivery: StubLoadDelivery(result: .success(overview)))
        await viewModel.load()
        viewModel.select(itemID: "w1")
        #expect(viewModel.selectedItem == item)
        viewModel.select(itemID: nil)
        #expect(viewModel.selectedItem == nil)
    }
}
