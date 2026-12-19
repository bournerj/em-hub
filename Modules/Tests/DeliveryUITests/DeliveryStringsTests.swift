import DeliveryComponent
import EMCore
import Foundation
import Testing

@testable import DeliveryUI

/// Checks that the catalog and the typed keys agree, and that values are
/// formatted the way the design shows them.
struct DeliveryStringsTests {
    private let blocked = WorkItem(
        id: "w", key: "PAY-482", title: "SSO handover", status: .inProgress, owner: "Aisha K.", points: 5,
        milestone: "Checkout 4.2", blocker: Blocker(waitingOn: "Identity team", age: .seconds(4 * 86400))
    )

    private let september21 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 21))!

    @Test func daysReadWithOneDecimal() {
        #expect(DeliveryMeasure.days(3.4).text == "3.4 days")
        #expect(DeliveryMeasure.days(4).text == "4.0 days")
        #expect(DeliveryMeasure.days(3.46).text == "3.5 days")
    }

    @Test func leadTimeNotesAreWorded() {
        #expect(DeliveryNote.leadTimeUp(from: 3.4).text == "Up from 3.4 days")
        #expect(DeliveryNote.leadTimeDown(from: 4.1).text == "Down from 4.1 days")
        #expect(DeliveryNote.leadTimeSteady.text == "Steady against the weeks before")
        #expect(DeliveryNote.leadTimeWeeks(1).text == "Median over 1 week")
        #expect(DeliveryNote.leadTimeWeeks(6).text == "Median over 6 weeks")
    }

    @Test func theLeadTimeChartShowsLastWeekAndIsSummarisedForVoiceOver() {
        let history = LeadTimeHistory(firstWeek: september21, medianDays: [3.4, 3.1, 3.8])
        #expect(history.values == [3.4, 3.1, 3.8])
        #expect(history.startLabel == "21 Sep")
        #expect(history.endLabel == "Last week: 3.8 days")
        #expect(history.summary == "Median days from first commit to production for each of the last 3 weeks, oldest first. Last week: 3.8 days")
        #expect(LeadTimeHistory(firstWeek: september21, medianDays: [3.4]).summary.contains("the last 1 week,"))
    }

    private func team(_ days: [Double]) -> TeamLeadTime {
        TeamLeadTime(team: "Payments", history: LeadTimeHistory(firstWeek: september21, medianDays: days))
    }

    @Test func aTeamsLeadTimeIsComparedWithItsOwnEarlierWeeksInWords() {
        let longer = team([4, 4, 4, 4, 5, 5, 5, 5])
        #expect(longer.recentText == "5.0 days")
        #expect(longer.earlierText == "4.0 days")
        #expect(longer.trendText == "25% longer")
        #expect(team([4, 4, 4, 4, 3, 3, 3, 3]).trendText == "25% shorter")
        #expect(team([4, 4, 4, 4, 4.2, 4.2, 4.2, 4.2]).trendText == "Steady")
    }

    @Test func aTeamWithTooLittleHistoryHasNothingToCompare() {
        let young = team([4, 4, 4])
        #expect(young.recentText == "4.0 days")
        #expect(young.earlierText == "No data")
        #expect(young.trendText == "Not enough history")
        #expect(team([]).recentText == "No data")
    }

    @Test func notesAreWorded() {
        #expect(DeliveryNote.pointsDone(done: 21, total: 31).text == "21 of 31 points done")
        #expect(DeliveryNote.blockedItem(key: "PAY-482", age: .seconds(4 * 86400)).text == "PAY-482, 4 days")
        #expect(DeliveryNote.upFrom(0.15).text == "Up from 15%")
        #expect(DeliveryNote.fromSprint(23).text == "From sprint 23")
        #expect(DeliveryNote.release(name: "Checkout 4.2", status: .onTrack).text == "Checkout 4.2, on track")
        #expect(DeliveryNote.nothingBlocked.text == "Nothing blocked")
    }

    @Test func sprintAndMeasuresReadLikeTheDesign() {
        #expect(Sprint(number: 24, day: 8, length: 10).subtitle == "Sprint 24, day 8 of 10")
        #expect(DeliveryMeasure.percent(0.68).text == "68%")
        #expect(DeliveryMeasure.count(3).text == "3")
    }

    @Test func blockedWorkIsMarkedOnTheCardAndInThePanel() {
        #expect(blocked.cardText == "PAY-482 SSO handover · Blocked")
        #expect(blocked.eyebrow == "Blocked · 4 days")
        #expect(blocked.facts.map(\.value) == ["In progress", "Aisha K.", "5", "Identity team", "Checkout 4.2"])
    }

    @Test func unblockedWorkShowsItsStatusAndOmitsWaitingOn() {
        let item = WorkItem(id: "w", key: "PAY-510", title: "Saved card nickname", status: .todo, owner: "Leo M.", points: nil)
        #expect(item.cardText == "PAY-510 Saved card nickname")
        #expect(item.eyebrow == "To do")
        #expect(item.facts.map(\.value) == ["To do", "Leo M.", "Not estimated"])
    }

    @Test func dependenciesNameTheirWork() {
        #expect(Dependency(id: "d", key: "PAY-482", title: "SSO handover", waitingOn: "w", age: .zero).work == "PAY-482 SSO handover")
        #expect(Dependency(id: "d", key: nil, title: "Passkey sign-in", waitingOn: "w", age: .zero).work == "Passkey sign-in")
    }

    @Test func everyMetricAndColumnHasATitle() {
        for kind in DeliveryMetricKind.allCases { #expect(!String(localized: kind.title).contains("metric.")) }
        for status in WorkStatus.allCases { #expect(!String(localized: status.title).contains("board.")) }
    }
}
