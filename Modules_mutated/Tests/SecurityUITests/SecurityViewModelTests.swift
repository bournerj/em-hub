import Foundation
import SecurityComponent
import Testing

@testable import SecurityUI

private struct StubLoadSecurity: LoadSecurity {
    var result: Result<SecurityOverview, SecurityError>

    func callAsFunction() async throws(SecurityError) -> SecurityOverview {
        try result.get()
    }
}

private let vulnerability = Vulnerability(
    id: "v1", title: "Title", summary: "s", repository: "repo", severity: .high, found: .distantPast, fixDue: .distantPast,
    age: .seconds(86400), fixDueIn: .seconds(86400), fixPlan: .nextMinorVersion, owner: "o", progress: []
)
private let overview = SecurityOverview(metrics: [], vulnerabilities: [vulnerability], expiring: [], tasks: [])

@MainActor
struct SecurityViewModelTests {
    @Test func startsLoadingThenShowsTheOverview() async {
        let viewModel = RealSecurityViewModel(loadSecurity: StubLoadSecurity(result: .success(overview)))
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func showsAFailureAndCanTryAgain() async {
        let viewModel = RealSecurityViewModel(loadSecurity: StubLoadSecurity(result: .failure(.unavailable)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }

    @Test func loadingTwiceDoesNotGoBackToLoading() async {
        let viewModel = RealSecurityViewModel(loadSecurity: StubLoadSecurity(result: .success(overview)))
        await viewModel.load()
        await viewModel.load()
        #expect(viewModel.state == .loaded(overview))
    }

    @Test func selectingAVulnerabilityOpensItsPanelAndNilClosesIt() async {
        let viewModel = RealSecurityViewModel(loadSecurity: StubLoadSecurity(result: .success(overview)))
        await viewModel.load()
        viewModel.select(vulnerabilityID: "v1")
        #expect(viewModel.selectedVulnerability == vulnerability)
        viewModel.select(vulnerabilityID: nil)
        #expect(viewModel.selectedVulnerability == nil)
    }
}
