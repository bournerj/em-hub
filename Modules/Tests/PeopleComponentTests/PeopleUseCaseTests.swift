import EMCore
import Foundation
import Testing

@testable import PeopleComponent

/// 17 December 2026, midday.
private let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

private struct FakePeopleRepository: PeopleRepository {
    var error: PeopleRepositoryError?

    func overview() async throws(PeopleRepositoryError) -> PeopleOverview {
        if let error { throw error }
        return SamplePeopleData.overview(now: december17)
    }

    func person(id: String) async throws(PeopleRepositoryError) -> Person {
        if let error { throw error }
        return SamplePeopleData.people(now: december17)[0]
    }
}

struct PeoplePrivacyTests {
    @Test func theEngineeringManagerSeesPeople() async throws {
        let useCase = LoadPeopleUseCase(repository: FakePeopleRepository(), audience: .engineeringManager)
        let overview = try await useCase()
        #expect(overview.people.count == 8)
        let person = try await LoadPersonUseCase(repository: FakePeopleRepository(), audience: .engineeringManager)(id: "leo")
        #expect(!person.name.isEmpty)
    }

    @Test func theHeadOfEngineeringNeverGetsPersonalData() async {
        let people = LoadPeopleUseCase(repository: FakePeopleRepository(), audience: .headOfEngineering)
        await #expect(throws: PeopleError.notPermitted) { try await people() }
        let person = LoadPersonUseCase(repository: FakePeopleRepository(), audience: .headOfEngineering)
        await #expect(throws: PeopleError.notPermitted) { try await person(id: "leo") }
    }

    @Test func theRepositoryIsNotAskedWhenNotPermitted() async {
        // A failing repository would report .unavailable, so .notPermitted proves it was never called.
        let repository = FakePeopleRepository(error: .unavailable)
        let people = LoadPeopleUseCase(repository: repository, audience: .headOfEngineering)
        await #expect(throws: PeopleError.notPermitted) { try await people() }
    }
}

struct LoadPeopleTests {
    @Test(arguments: [
        (PeopleRepositoryError.notFound, PeopleError.notFound),
        (.unavailable, .unavailable),
    ])
    func mapsRepositoryErrors(repositoryError: PeopleRepositoryError, expected: PeopleError) async {
        let repository = FakePeopleRepository(error: repositoryError)
        await #expect(throws: expected) { try await LoadPeopleUseCase(repository: repository, audience: .engineeringManager)() }
        await #expect(throws: expected) {
            try await LoadPersonUseCase(repository: repository, audience: .engineeringManager)(id: "x")
        }
    }
}

struct SamplePeopleDataTests {
    private let overview = SamplePeopleData.overview(now: december17)
    private func metric(_ kind: PeopleMetricKind) -> PeopleFigure<PeopleMetricKind> { overview.metrics.first { $0.kind == kind }! }

    @Test func figuresAreWorkedOutFromTheLists() {
        #expect(metric(.teamSize).measure == .count(8))
        #expect(metric(.teamSize).note == .openRoles(1))
        #expect(metric(.hiring).measure == .count(4))
        #expect(metric(.reviewsDue).measure == .count(1))
        #expect(metric(.singlePointsOfKnowledge).measure == .count(2))
        #expect(metric(.singlePointsOfKnowledge).tone == .bad)
    }

    @Test func aLongGapSinceTheLastOneToOneNeedsAttention() {
        let rows = overview.people
        #expect(rows.first { $0.id == "leo" }?.oneToOneTone == .warn)
        #expect(rows.first { $0.id == "tom" }?.oneToOneTone == .neutral)
    }

    @Test func aRoleWithNoSuccessorIsAGap() {
        #expect(overview.succession.map(\.isGap) == [false, true])
    }

    @Test func leosRecordHasEveryFigureAndAProbationReview() {
        let leo = SamplePeopleData.people(now: december17).first { $0.id == "leo" }!
        #expect(leo.metrics.map(\.kind) == PersonMetricKind.allCases)
        #expect(leo.monthsInTeam == 5)
        #expect(leo.metrics.first { $0.kind == .probationReview }?.tone == .warn)
        #expect(leo.growthPlan.map(\.tone) == [.warn, .good, .neutral])
        #expect(leo.work.map(\.tone) == [.neutral, .warn])
    }

    @Test func someoneNotOnProbationHasNoProbationFigure() {
        let tom = SamplePeopleData.people(now: december17).first { $0.id == "tom" }!
        #expect(!tom.metrics.map(\.kind).contains(.probationReview))
        #expect(tom.metrics.first { $0.kind == .leaveLeft }?.note == .noLeaveBooked || tom.leaveDaysBooked > 0)
    }

    @Test func leaveBeginsOnTheNextOccurrenceOfItsDate() {
        let aisha = SamplePeopleData.people(now: december17).first { $0.id == "aisha" }!
        let calendar = Calendar.current
        #expect(calendar.component(.day, from: aisha.leave!.start) == 22)
        #expect(calendar.component(.year, from: aisha.leave!.start) == 2026)
    }
}
