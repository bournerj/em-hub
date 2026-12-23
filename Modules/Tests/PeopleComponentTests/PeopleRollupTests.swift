import EMCore
import Foundation
import Testing

@testable import PeopleComponent

private struct FakeRollupRepository: PeopleRollupRepository {
    var fails = false

    func rollup() async throws(PeopleRepositoryError) -> PeopleRollup {
        if fails { throw .unavailable }
        return SamplePeopleRollupData.rollup(now: .now)
    }
}

struct LoadPeopleRollupTests {
    @Test func totalsAreDerivedFromTheTeams() async throws {
        let rollup = try await LoadPeopleRollupUseCase(repository: FakeRollupRepository())()
        #expect(rollup.engineers == 30)
        #expect(rollup.openRoles == 2)
        #expect(rollup.successionGaps == 2)
        #expect(rollup.gaps.count == 2)
        #expect(Int((rollup.capacity * 100).rounded()) == 77)
        #expect(rollup.capacityTone == .neutral)
    }

    @Test func teamsAreListedAlphabeticallyAndNeverRanked() async throws {
        let rollup = try await LoadPeopleRollupUseCase(repository: FakeRollupRepository())()
        #expect(rollup.teams.map(\.team) == ["Data", "Identity", "Mobile", "Payments"])
    }

    @Test func rolledUpDataHoldsNoNamesOrNotes() async throws {
        let rollup = try await LoadPeopleRollupUseCase(repository: FakeRollupRepository())()
        let text = String(describing: rollup)
        for name in ["Aisha", "Leo", "Priya", "Tom", "Mei", "Sam", "Dan", "Ines"] {
            #expect(!text.contains(name))
        }
    }

    @Test func mapsRepositoryErrors() async {
        await #expect(throws: PeopleError.unavailable) { try await LoadPeopleRollupUseCase(repository: FakeRollupRepository(fails: true))() }
    }
}

struct TeamPeopleTests {
    @Test func lowCapacityNeedsAttention() {
        #expect(TeamPeople(team: "t", size: 1, openRoles: 0, specialisms: [], capacity: 0.71).capacityTone == .warn)
        #expect(TeamPeople(team: "t", size: 1, openRoles: 0, specialisms: [], capacity: 0.82).capacityTone == .neutral)
    }

    @Test func lowCapacityAcrossTeamsNeedsAttention() {
        func tone(_ capacity: Double) -> Tone {
            PeopleRollup(
                teams: [TeamPeople(team: "t", size: 4, openRoles: 0, specialisms: [], capacity: capacity)], gaps: [],
                candidatesInPipeline: 0, candidatesAtOffer: 0
            ).capacityTone
        }
        #expect(tone(0.7) == .warn)
        #expect(tone(0.75) == .neutral)
        #expect(tone(0.8) == .neutral)
    }
}
