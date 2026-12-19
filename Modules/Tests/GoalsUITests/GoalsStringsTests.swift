import Foundation
import GoalsComponent
import Testing

@testable import GoalsUI

/// Checks that the catalog and the typed keys agree, and that values are
/// formatted the way the design shows them.
struct GoalsStringsTests {
    @Test func periodAndStatusLineReadLikeTheDesign() {
        #expect(GoalPeriod(year: 2026, quarter: 4).text == "Q4 2026")
        let objective = TeamObjective(id: "o", title: "t", team: "Payments", progress: 72, status: .onTrack, keyResults: [])
        #expect(objective.statusLine == "72% · On track")
        #expect(ObjectiveStatus.atRisk.text == "At risk")
    }

    @Test func keyResultValuesAreFormatted() {
        #expect(KeyResultValue.measure(99.7, .percent).text == "99.7%")
        #expect(KeyResultValue.fraction(done: 12, of: 14).text == "12 of 14")
        #expect(KeyResultValue.done.text == "Done")
        #expect(KeyResultValue.notYet.text == "Not yet")
        #expect(KeyResultValue.measure(8, .perWeek).text == "8 per week")
        #expect(KeyResultValue.currency(1.84, code: "GBP").text.contains("1.84"))
        #expect(KeyResultValue.measure(240, .milliseconds).text.contains("240"))
    }

    @Test func keyResultsBecomeFacts() {
        let objective = TeamObjective(
            id: "o", title: "t", team: "Payments", progress: 10, status: .atRisk,
            keyResults: [KeyResult(id: "k", title: "Successor named for ledger", value: .notYet)]
        )
        #expect(objective.keyResultFacts.map(\.value) == ["Not yet"])
    }
}
