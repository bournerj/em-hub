import EMCore
import Foundation
import Testing

@testable import PeopleComponent

/// 17 December 2026, midday.
private let december17 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 12))!

private struct FakePeopleRepository: PeopleRepository {
    var error: PeopleRepositoryError?

    func overview(team: String) async throws(PeopleRepositoryError) -> PeopleOverview {
        if let error { throw error }
        return SamplePeopleData.overview(now: december17, team: team)
    }

    func person(id: String) async throws(PeopleRepositoryError) -> Person {
        if let error { throw error }
        return SamplePeopleData.people(now: december17)[0]
    }
}

struct PeoplePrivacyTests {
    @Test func theEngineeringManagerSeesPeople() async throws {
        let useCase = LoadPeopleUseCase(repository: FakePeopleRepository(), audience: .engineeringManager(team: "Payments"))
        let overview = try await useCase()
        #expect(overview.people.count == 8)
        let person = try await LoadPersonUseCase(repository: FakePeopleRepository(), audience: .engineeringManager(team: "Payments"))(id: "leo")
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
        await #expect(throws: expected) { try await LoadPeopleUseCase(repository: repository, audience: .engineeringManager(team: "Payments"))() }
        await #expect(throws: expected) {
            try await LoadPersonUseCase(repository: repository, audience: .engineeringManager(team: "Payments"))(id: "x")
        }
    }
}

struct SamplePeopleDataTests {
    private let overview = SamplePeopleData.overview(now: december17, team: "Payments")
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

/// Each manager sees their own team and nobody else's.
struct PeopleTeamTests {
    private let repository = SamplePeopleRepository(delay: .zero, now: { december17 })
    private static let teams = ["Data", "Identity", "Mobile", "Payments"]

    private func person(_ id: String, asManagerOf team: String) async throws(PeopleError) -> Person {
        try await LoadPersonUseCase(repository: repository, audience: .engineeringManager(team: team))(id: id)
    }

    @Test(arguments: teams)
    func aManagerSeesEveryoneInTheirTeamAndNobodyElse(team: String) async throws {
        let overview = try await LoadPeopleUseCase(repository: repository, audience: .engineeringManager(team: team))()
        let everyone = SamplePeopleData.people(now: december17)
        #expect(!overview.people.isEmpty)
        #expect(Set(overview.people.map(\.id)) == Set(everyone.filter { $0.team == team }.map(\.id)))
    }

    @Test(arguments: teams)
    func onlyTheirOwnManagerCanOpenSomeonesRecord(team: String) async throws {
        for someone in SamplePeopleData.people(now: december17) {
            if someone.team == team {
                #expect(try await person(someone.id, asManagerOf: team) == someone)
            } else {
                await #expect(throws: PeopleError.notFound) { try await person(someone.id, asManagerOf: team) }
            }
        }
    }

    @Test func anotherTeamsPersonLooksTheSameAsNobody() async {
        await #expect(throws: PeopleError.notFound) { try await person("nobody", asManagerOf: "Mobile") }
        await #expect(throws: PeopleError.notFound) { try await person("leo", asManagerOf: "Mobile") }
    }

    @Test func aManagerWithNoTeamSeesNobody() async throws {
        let overview = try await LoadPeopleUseCase(repository: repository, audience: .engineeringManager(team: ""))()
        #expect(overview.people.isEmpty)
        #expect(overview.succession.isEmpty)
        await #expect(throws: PeopleError.notFound) { try await person("leo", asManagerOf: "") }
    }

    @Test func everyRecordHasItsOwnID() {
        let ids = SamplePeopleData.people(now: december17).map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func successorsAreInTheSameTeam() {
        for team in Self.teams {
            let overview = SamplePeopleData.overview(now: december17, team: team)
            #expect(Set(overview.succession.compactMap(\.successor)).isSubset(of: overview.people.map(\.name)))
        }
    }

    @Test func theTeamsAddUpToTheRollup() {
        let rollup = SamplePeopleRollupData.rollup(now: december17)
        var candidates = 0, offers = 0
        for team in rollup.teams {
            let overview = SamplePeopleData.overview(now: december17, team: team.team)
            #expect(overview.people.count == team.size)
            #expect(overview.openRoles == team.openRoles)
            #expect(overview.metrics.first { $0.kind == .capacityNextSprint }?.measure == .percent(team.capacity))
            #expect(overview.succession.filter(\.isGap).count == rollup.gaps.first { $0.team == team.team }?.count ?? 0)
            candidates += overview.hiring.reduce(0) { $0 + $1.candidates }
            offers += overview.hiring.first { $0.kind == .offer }?.candidates ?? 0
        }
        #expect(candidates == rollup.candidatesInPipeline)
        #expect(offers == rollup.candidatesAtOffer)
    }
}

struct PeopleFigureTests {
    private func figure(_ kind: PeopleMetricKind, team: String) -> PeopleFigure<PeopleMetricKind> {
        SamplePeopleData.overview(now: december17, team: team).metrics.first { $0.kind == kind }!
    }

    private func person(_ id: String) -> Person { SamplePeopleData.people(now: december17).first { $0.id == id }! }
    private func note(_ kind: PersonMetricKind, _ person: Person) -> PeopleNote? { person.metrics.first { $0.kind == kind }?.note }

    @Test func aReviewToWriteNeedsAttentionAndNoneIsGood() {
        #expect(figure(.reviewsDue, team: "Payments").tone == .warn)
        #expect(figure(.reviewsDue, team: "Data").tone == .good)
    }

    @Test func onlyATeamThatDependsOnOnePersonSaysWhatFor() {
        #expect(figure(.singlePointsOfKnowledge, team: "Identity").note == .knowledgeAreas(["Token signing"]))
        #expect(figure(.singlePointsOfKnowledge, team: "Data").note == PeopleNote.none)
    }

    @Test func onlyPeopleWithLeaveHaveDaysBooked() {
        #expect(person("aisha").leaveDaysBooked == 4 && note(.leaveLeft, person("aisha")) == .leaveBooked(days: 4))
        #expect(person("mei").leaveDaysBooked == 0 && note(.leaveLeft, person("mei")) == .noLeaveBooked)
    }

    @Test func onlyTheNamedSuccessorIsShownAsOne() {
        for someone in SamplePeopleData.people(now: december17) where someone.team == "Mobile" {
            #expect(someone.succession == (someone.name == "Freya Lund" ? .successor(forRole: "iOS technical lead") : .notNamed))
        }
    }

    @Test func aSuccessorWhoIsNotReadyIsStillAGap() {
        #expect(SuccessionRole(id: "a", role: "r", successor: "Hana Sato", readiness: .gap).isGap)
        #expect(SuccessionRole(id: "b", role: "r", successor: nil, readiness: .ready(months: 1...2)).isGap)
        #expect(!SuccessionRole(id: "c", role: "r", successor: "Hana Sato", readiness: .ready(months: 1...2)).isGap)
    }

    @Test func workNeedsAttentionFromTheThirdDayOfWaiting() {
        func tone(days: Int) -> Tone { CurrentWork(id: "w", title: "t", status: .waiting(.seconds(days * 86400))).tone }
        #expect(tone(days: 2) == .neutral && tone(days: 3) == .warn && tone(days: 4) == .warn)
    }

    @Test func aRecordSaysWhenAOneToOneIsOverdue() {
        #expect(person("leo").oneToOneTone == .warn && person("tom").oneToOneTone == .neutral)
    }
}
