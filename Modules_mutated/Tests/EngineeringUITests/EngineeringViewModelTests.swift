import EngineeringComponent
import Foundation
import Testing

@testable import EngineeringUI

private struct StubLoadEngineering: LoadEngineering {
    var result: Result<EngineeringOverview, EngineeringError>

    func callAsFunction() async throws(EngineeringError) -> EngineeringOverview {
        try result.get()
    }
}

private struct StubLoadRepository: LoadRepository {
    var result: Result<RepositoryDetail, EngineeringError>

    func callAsFunction(id: String) async throws(EngineeringError) -> RepositoryDetail {
        try result.get()
    }
}

private let overview = EngineeringOverview(
    metrics: [], repositoryCount: 0, repositories: [], reviewQueue: [], engineers: [], tooling: []
)

@MainActor
struct EngineeringViewModelTests {
    @Test func startsLoadingThenShowsTheOverview() async {
        let viewModel = RealEngineeringViewModel(loadEngineering: StubLoadEngineering(result: .success(overview)))
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func showsAFailure() async {
        let viewModel = RealEngineeringViewModel(loadEngineering: StubLoadEngineering(result: .failure(.unavailable)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }

    @Test func loadingTwiceDoesNotGoBackToLoading() async {
        let viewModel = RealEngineeringViewModel(loadEngineering: StubLoadEngineering(result: .success(overview)))
        await viewModel.load()
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func aMissingRepositoryIsNotFound() async {
        let viewModel = RealRepositoryViewModel(id: "x", loadRepository: StubLoadRepository(result: .failure(.notFound)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.notFound))
    }

    @Test func reloadingAfterAFailureLoadsAgain() async {
        let viewModel = RealRepositoryViewModel(id: "x", loadRepository: StubLoadRepository(result: .failure(.unavailable)))
        await viewModel.load()
        await viewModel.reload()
        #expect(viewModel.state == .failed(.unavailable))
    }
}
