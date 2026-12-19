import EMCore
import Foundation
import Testing

@testable import DeliveryComponent

private struct FakeRollupRepository: DeliveryRollupRepository {
    var fails = false

    func rollup() async throws(DeliveryRepositoryError) -> DeliveryRollup {
        if fails { throw .unavailable }
        return SampleDeliveryRollupData.rollup(now: .now)
    }
}

struct LoadDeliveryRollupTests {
    @Test func laneAreAlphabeticalAndEveryBarFitsTheRoadmap() async throws {
        let rollup = try await LoadDeliveryRollupUseCase(repository: FakeRollupRepository())()
        #expect(rollup.lanes.map(\.team) == ["Data", "Identity", "Mobile", "Payments"])
        for bar in rollup.lanes.flatMap(\.bars) {
            #expect(bar.start >= rollup.start && bar.end <= rollup.end && bar.start < bar.end)
        }
    }

    @Test func dependenciesAreOldestFirst() async throws {
        let rollup = try await LoadDeliveryRollupUseCase(repository: FakeRollupRepository())()
        #expect(rollup.dependencies.map(\.age) == rollup.dependencies.map(\.age).sorted(by: >))
    }

    @Test func mapsRepositoryErrors() async {
        await #expect(throws: DeliveryError.unavailable) { try await LoadDeliveryRollupUseCase(repository: FakeRollupRepository(fails: true))() }
    }
}

struct RollupToneTests {
    @Test func lateBarsAndOldDependenciesNeedAttention() {
        let onTime = RoadmapBar(id: "a", title: "t", start: .now, end: .now, late: nil)
        let late = RoadmapBar(id: "b", title: "t", start: .now, end: .now, late: .seconds(14 * 86400))
        #expect(onTime.tone == .neutral && late.tone == .warn)
        func age(_ days: Int) -> Tone { CrossTeamDependency(id: "d", work: "w", team: "t", waitingOn: "o", age: .seconds(days * 86400)).tone }
        #expect(age(1) == .neutral && age(2) == .warn && age(4) == .bad)
    }
}
