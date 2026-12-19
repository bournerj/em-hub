import Foundation
import ServiceComponent
import Testing

@testable import ServiceUI

private struct StubLoadRollup: LoadServiceRollup {
    var result: Result<ServiceRollup, ServiceError>

    func callAsFunction() async throws(ServiceError) -> ServiceRollup { try result.get() }
}

private let rollup = ServiceRollup(figures: [], teams: [], incidents: [])

@MainActor
struct ServiceRollupViewModelTests {
    @Test func startsLoadingThenShowsTheRollup() async {
        let viewModel = RealServiceRollupViewModel(loadServiceRollup: StubLoadRollup(result: .success(rollup)))
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(rollup))
    }

    @Test func showsAFailure() async {
        let viewModel = RealServiceRollupViewModel(loadServiceRollup: StubLoadRollup(result: .failure(.unavailable)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }
}

struct ServiceRollupTextTests {
    @Test func notesAreWorded() {
        #expect(ServiceRollupNote.onTarget.text == "On target")
        #expect(ServiceRollupNote.downFrom(3).text == "Down from 3")
        #expect(ServiceRollupNote.target(.percent(0.999, decimals: 1)).text == "Target 99.9%")
    }
}
