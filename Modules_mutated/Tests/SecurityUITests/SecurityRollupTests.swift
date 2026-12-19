import Foundation
import SecurityComponent
import Testing

@testable import SecurityUI

private struct StubLoadRollup: LoadSecurityRollup {
    var result: Result<SecurityRollup, SecurityError>

    func callAsFunction() async throws(SecurityError) -> SecurityRollup { try result.get() }
}

private let rollup = SecurityRollup(figures: [], teams: [], audits: [])

@MainActor
struct SecurityRollupViewModelTests {
    @Test func startsLoadingThenShowsTheRollup() async {
        let viewModel = RealSecurityRollupViewModel(loadSecurityRollup: StubLoadRollup(result: .success(rollup)))
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(rollup))
    }

    @Test func showsAFailure() async {
        let viewModel = RealSecurityRollupViewModel(loadSecurityRollup: StubLoadRollup(result: .failure(.unavailable)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }
}

struct SecurityRollupTextTests {
    @Test func notesAreWorded() {
        #expect(SecurityRollupNote.downFrom(11).text == "Down from 11")
        #expect(SecurityRollupNote.teams(["Mobile", "Payments"]).text == "Mobile and Payments")
        #expect(SecurityRollupNote.noneOpen.text == "None open")
    }

    @Test func auditsCoveringEveryTeamSayAll() {
        let all = AuditEntry(id: "a", title: "t", teams: [], due: .now, dueIn: .zero)
        let two = AuditEntry(id: "b", title: "t", teams: ["Identity", "Payments"], due: .now, dueIn: .zero)
        #expect(all.teamsText == "All")
        #expect(two.teamsText == "Identity and Payments")
    }
}
