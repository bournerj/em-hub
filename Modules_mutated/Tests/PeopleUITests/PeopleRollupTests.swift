import Foundation
import PeopleComponent
import Testing

@testable import PeopleUI

private struct StubLoadRollup: LoadPeopleRollup {
    var result: Result<PeopleRollup, PeopleError>

    func callAsFunction() async throws(PeopleError) -> PeopleRollup { try result.get() }
}

private let rollup = PeopleRollup(
    teams: [TeamPeople(team: "Data", size: 6, openRoles: 1, specialisms: ["Pipelines", "analytics"], capacity: 0.82)],
    gaps: [TeamSuccessionGaps(team: "Data", count: 1)], candidatesInPipeline: 17, candidatesAtOffer: 1, capacityReason: "Christmas leave"
)

@MainActor
struct PeopleRollupViewModelTests {
    @Test func startsLoadingThenShowsTheRollup() async {
        let viewModel = RealPeopleRollupViewModel(loadPeopleRollup: StubLoadRollup(result: .success(rollup)))
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(rollup))
    }

    @Test func showsAFailure() async {
        let viewModel = RealPeopleRollupViewModel(loadPeopleRollup: StubLoadRollup(result: .failure(.unavailable)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }
}

struct PeopleRollupTextTests {
    @Test func figuresAreWorded() {
        #expect(rollup.value(for: .engineers) == "6")
        #expect(rollup.note(for: .engineers) == "1 open role")
        #expect(rollup.note(for: .candidatesInPipeline) == "1 at offer")
        #expect(rollup.note(for: .successionGaps) == "Across 1 team")
        #expect(rollup.note(for: .capacityNextFortnight) == "Christmas leave")
        #expect(rollup.value(for: .capacityNextFortnight) == "82%")
    }

    @Test func gapsAreBadAndNeverEmptyWhenNone() {
        #expect(rollup.tone(for: .successionGaps) == .bad)
        let none = PeopleRollup(teams: [], gaps: [], candidatesInPipeline: 0, candidatesAtOffer: 0, capacityReason: nil)
        #expect(none.tone(for: .successionGaps) == .good)
    }
}
