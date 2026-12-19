import Foundation
import ServiceComponent
import Testing

@testable import ServiceUI

private struct StubLoadService: LoadService {
    var result: Result<ServiceOverview, ServiceError>

    func callAsFunction() async throws(ServiceError) -> ServiceOverview {
        try result.get()
    }
}

private struct StubLoadIncident: LoadIncident {
    var result: Result<IncidentDetail, ServiceError>

    func callAsFunction(id: String) async throws(ServiceError) -> IncidentDetail {
        try result.get()
    }
}

private let ticket = SupportTicket(
    id: "t1", key: "SUP-1", title: "Title", summary: "s", priority: 2, owner: .unassigned, service: "svc",
    raised: .distantPast, resolveBy: .distantPast, slaLeft: .seconds(3600), activity: []
)
private let overview = ServiceOverview(metrics: [], tickets: [ticket], incidents: [], onCall: [], pagesOutOfHoursThisWeek: 0)

@MainActor
struct ServiceViewModelTests {
    @Test func startsLoadingThenShowsTheOverview() async {
        let viewModel = RealServiceViewModel(loadService: StubLoadService(result: .success(overview)))
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func showsAFailure() async {
        let viewModel = RealServiceViewModel(loadService: StubLoadService(result: .failure(.unavailable)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }

    @Test func loadingTwiceDoesNotGoBackToLoading() async {
        let viewModel = RealServiceViewModel(loadService: StubLoadService(result: .success(overview)))
        await viewModel.load()
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func selectingATicketOpensItsPanelAndNilClosesIt() async {
        let viewModel = RealServiceViewModel(loadService: StubLoadService(result: .success(overview)))
        await viewModel.load()
        viewModel.select(ticketID: "t1")
        #expect(viewModel.selectedTicket == ticket)
        viewModel.select(ticketID: nil)
        #expect(viewModel.selectedTicket == nil)
    }

    @Test func aMissingIncidentIsNotFound() async {
        let viewModel = RealIncidentViewModel(id: "x", loadIncident: StubLoadIncident(result: .failure(.notFound)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.notFound))
    }
}
