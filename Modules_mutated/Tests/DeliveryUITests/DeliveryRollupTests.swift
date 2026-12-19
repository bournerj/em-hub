import DeliveryComponent
import Foundation
import Testing

@testable import DeliveryUI

private struct StubLoadRollup: LoadDeliveryRollup {
    var result: Result<DeliveryRollup, DeliveryError>

    func callAsFunction() async throws(DeliveryError) -> DeliveryRollup { try result.get() }
}

private let calendar = Calendar.current
private let december1 = calendar.date(from: DateComponents(year: 2026, month: 12, day: 1))!
private let may1 = calendar.date(from: DateComponents(year: 2027, month: 5, day: 1))!
private let rollup = DeliveryRollup(start: december1, end: may1, lanes: [], dependencies: [])

@MainActor
struct DeliveryRollupViewModelTests {
    @Test func startsLoadingThenShowsTheRollup() async {
        let viewModel = RealDeliveryRollupViewModel(loadDeliveryRollup: StubLoadRollup(result: .success(rollup)))
        #expect(viewModel.state == .loading)
        await viewModel.load()
        #expect(viewModel.state == .loaded(rollup))
    }

    @Test func showsAFailure() async {
        let viewModel = RealDeliveryRollupViewModel(loadDeliveryRollup: StubLoadRollup(result: .failure(.unavailable)))
        await viewModel.load()
        #expect(viewModel.state == .failed(.unavailable))
    }
}

struct DeliveryRollupTextTests {
    @Test func theRangeAndAxisCoverTheMonths() {
        #expect(rollup.rangeText == "December to April")
        #expect(rollup.axisMonths.map(\.id) == [0, 1, 2, 3, 4])
        #expect(rollup.fraction(of: december1) == 0)
        #expect(rollup.fraction(of: may1) == 1)
    }

    @Test func lateBarsSaySoAndEveryBarIsReadAloud() {
        let late = RoadmapBar(id: "p", title: "Passkey sign-in", start: december1, end: may1, late: .seconds(14 * 86400))
        #expect(late.text == "Passkey sign-in, 2 weeks late")
        #expect(late.spokenText.hasPrefix("Passkey sign-in, 2 weeks late, 1 December to"))
        #expect(RoadmapBar(id: "q", title: "Reporting", start: december1, end: may1, late: nil).text == "Reporting")
    }
}
