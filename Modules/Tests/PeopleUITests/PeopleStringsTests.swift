import EMCore
import Foundation
import PeopleComponent
import Testing

@testable import PeopleUI

/// Checks that the catalog and the typed keys agree, and that values are
/// formatted the way the design shows them.
struct PeopleStringsTests {
    private let december21 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 21))!
    private let december22 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 22))!
    private let december31 = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 31))!

    @Test func notesAreWorded() {
        #expect(PeopleNote.openRoles(1).text == "1 open role")
        #expect(PeopleNote.openRoles(2).text == "2 open roles")
        #expect(PeopleNote.holiday("Christmas").text == "Holiday over Christmas")
        #expect(PeopleNote.review(.probation, due: december21).text == "Probation, 21 Dec")
        #expect(PeopleNote.knowledgeAreas(["Ledger", "card vault"]).text == "Ledger, card vault")
        #expect(PeopleNote.ago(.seconds(21 * 86400)).text == "3 weeks ago")
        #expect(PeopleNote.leaveBooked(days: 1).text == "1 day booked")
    }

    @Test func measuresReadLikeTheDesign() {
        #expect(PeopleMeasure.percent(0.81).text == "81%")
        #expect(PeopleMeasure.months(5).text == "5 months")
        #expect(PeopleMeasure.days(6).text == "6 days")
        #expect(PeopleMeasure.date(december21).text == "21 Dec")
    }

    @Test func leaveAndSuccessionReadLikeTheDesign() {
        #expect(LeavePeriod(start: december22, end: december31).text == "22 to 31 Dec")
        #expect(SuccessionRole(id: "r", role: "Platform technical lead", successor: "Aisha Khan", readiness: .ready(months: 6...12)).readyText == "6 to 12 months")
        let gap = SuccessionRole(id: "r", role: "Ledger owner", successor: nil, readiness: .gap)
        #expect(gap.successorText == "None named")
        #expect(gap.readyText == "Gap")
    }

    @Test func aPersonsPanelIsWorded() {
        let leo = SamplePeopleSample.leo
        #expect(leo.panelTitle == "Actions for Leo")
        #expect(leo.subtitle == "Engineer · @leom")
        #expect(leo.facts.map(\.value) == ["Checkout web", "Release process", "From 21 December", "Not a named successor"])
        #expect(OpenAction(id: "a", title: "Write probation review", due: december21).line == "Write probation review, 21 Dec")
        #expect(OpenAction(id: "b", title: "Book a 1:1 this week", due: nil).line == "Book a 1:1 this week")
    }

    @Test func workStatusIsWorded() {
        #expect(CurrentWork(id: "w", title: "t", status: .waiting(.seconds(3 * 86400))).statusText == "Waiting 3 days")
        #expect(CurrentWork(id: "w", title: "t", status: .inProgress).statusText == "In progress")
    }

    @Test func everyTitleExists() {
        for kind in PeopleMetricKind.allCases { #expect(!String(localized: kind.title).contains("metric.")) }
        for kind in PersonMetricKind.allCases { #expect(!String(localized: kind.title).contains("metric.")) }
        for kind in HiringStageKind.allCases { #expect(!String(localized: kind.title).contains("stage.")) }
    }
}

private enum SamplePeopleSample {
    static let leo = Person(
        id: "leo", name: "Leo Martin", team: "Payments", firstName: "Leo", role: "Engineer", handle: "leom", specialism: "Checkout web",
        alsoKnows: ["Release process"], joined: .distantPast, monthsInTeam: 5, probation: nil,
        lastOneToOne: .distantPast, sinceLastOneToOne: .zero, leave: nil, leaveDaysLeft: 6, leaveDaysBooked: 0,
        growthPlanAgreed: .distantPast, growthPlan: [], notes: [], work: [], summary: "",
        onCallFrom: Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 21)),
        succession: .notNamed, actions: []
    )
}
