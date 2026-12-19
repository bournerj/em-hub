import ActionsComponent
import Foundation
import Testing

@testable import ActionsUI

/// Checks that the catalog and the typed keys agree, and that values are
/// formatted the way the design shows them.
struct ActionsStringsTests {
    private func action(dueIn days: Int, source: ActionSource = .escalation) -> OpenAction {
        OpenAction(id: "a", title: "Write the review", source: source, due: .now, dueIn: .seconds(days * 86400))
    }

    @Test func dueDatesReadLikeTheDesign() {
        #expect(action(dueIn: 0).dueText == "Today")
        #expect(action(dueIn: -2).dueText == "2 days late")
        #expect(!action(dueIn: 4).dueText.isEmpty)
    }

    @Test func sourcesAreNamed() {
        #expect(ActionSource.escalation.text == "Escalation")
        #expect(ActionSource.area(.risks).text == "Risks and decisions")
        #expect(ActionSource.area(.finance).text == "Finance")
    }

    @Test func theCircleHasASpokenLabel() {
        #expect(action(dueIn: 0).completeLabel == "Mark done: Write the review")
    }

    @Test func everyGroupHasATitle() {
        for group in ActionGroup.allCases {
            #expect(!String(localized: group.title).contains("group."))
        }
    }
}
