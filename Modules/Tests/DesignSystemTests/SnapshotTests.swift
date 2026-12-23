import DesignSystem
import SwiftUI
import Testing

/// Pictures of every design-system component, light and dark. A change that
/// moves a pixel shows up here, so it is a decision, not an accident.
@MainActor
struct ComponentSnapshotTests {
    @Test func badges() {
        assertAppearances(of: HStack {
            DSBadge("Neutral", tone: .neutral)
            DSBadge("Navy", tone: .navy)
            DSBadge("Red", tone: .red)
            DSBadge("Amber", tone: .amber)
        })
    }

    @Test func statusText() {
        assertAppearances(of: VStack(alignment: .leading) {
            DSStatusText("On track", tone: .neutral)
            DSStatusText("Healthy", tone: .good)
            DSStatusText("Slipping", tone: .warn)
            DSStatusText("Breached", tone: .bad)
        })
    }

    @Test func buttons() {
        assertAppearances(of: HStack {
            DSButton("Primary", action: {})
            DSButton("Secondary", kind: .secondary, action: {})
            DSButton("Saving", isLoading: true, action: {})
        })
    }

    @Test func tableWithButtonCells() {
        assertAppearances(of: DSTable("Done", meta: "Most recent first", columns: ["Action", "Done", "Change"]) {
            DSTableRow {
                DSTableText("Write the review", isFirstColumn: true)
                DSTableText("21 Dec", secondary: true)
                DSTableButton("Reopen", accessibilityLabel: "Reopen: Write the review", isWorking: false) {}
            }
            DSTableRow {
                DSTableText("Book the offsite", isFirstColumn: true)
                DSTableText("20 Dec", secondary: true)
                DSTableButton("Reopen", accessibilityLabel: "Reopen: Book the offsite", isWorking: true) {}
            }
        }, width: 560)
    }

    @Test func formControls() {
        assertAppearances(of: VStack(alignment: .leading, spacing: 12) {
            DSSegmentedControl("Level", selection: 1, options: [(0, "Low"), (1, "Medium"), (2, "High")]) { _ in }
            DSSegmentedControl("Level", selection: 2, options: [(0, "Low"), (1, "Medium"), (2, "High")], isWorking: true) { _ in }
            DSTextField("What will be done?", text: .constant("")) {}
            DSTextField("What will be done?", text: .constant("Call the vendor"), isWorking: true) {}
        }, width: 360)
    }

    @Test func formSheet() {
        assertAppearances(of: FormExample(text: "Ask Tom about the invoice", choice: 1), width: 432)
    }

    @Test func formSheetWithProblems() {
        assertAppearances(of: FormExample(
            textError: "Say what needs doing.", choiceError: "Choose an area.", failure: "Couldn't add it. Try again."
        ), width: 432)
    }

    @Test func buttonRowsWrapWhenNarrow() {
        let row = DSButtonRow {
            DSButton("Send reply", action: {})
            DSButton("Acknowledge", kind: .secondary, action: {})
            DSButton("Add action", kind: .secondary, action: {})
        }
        assertAppearances(of: VStack(alignment: .leading, spacing: 24) {
            row.frame(width: 360, alignment: .leading)
            row.frame(width: 240, alignment: .leading)
        }, width: 400)
    }

    @Test func stats() {
        assertAppearances(of: DSStatStrip {
            DSStat(label: "Uptime", value: "99.97%", caption: "Above target", tone: .good)
            DSStat(label: "Errors", value: "1.2%", caption: "Rising", tone: .warn)
            DSStat(loadingLabel: "Cost")
        }, width: 640)
    }

    @Test func actionRows() {
        assertAppearances(of: DSRowList {
            DSActionRow(
                title: "Write the review", source: "People", dueText: "Due today", tone: .warn,
                completeLabel: "Mark done: Write the review", isCompleting: false, onComplete: {}
            )
            DSActionRow(
                title: "Reply to Morgan", source: "Escalation", dueText: "Overdue", tone: .bad,
                completeLabel: "Mark done: Reply to Morgan", isCompleting: true, onComplete: {}
            )
        }, width: 640)
    }

    @Test func attentionRows() {
        assertAppearances(of: DSRowList {
            DSAttentionRow(
                badge: "Critical", badgeTone: .red, title: "Ledger migration at risk",
                detail: "Two teams blocked", owner: "Sam Okafor", age: "2d", isSelected: false
            )
            DSAttentionRow(
                badge: "Watch", badgeTone: .amber, title: "Passkey rollout slipping",
                detail: "One week behind", owner: "Ines Rao", age: "1d", isSelected: true
            )
        }, width: 640)
    }

    @Test func barChart() {
        assertAppearances(of: DSBarChart(
            title: "Deploys per week", values: [4, 6, 5, 8, 7, 9], startLabel: "Oct", endLabel: "Dec",
            endTone: .good, summary: "Up from 4 to 9 over the quarter"
        ), width: 480)
    }

    @Test func objective() {
        assertAppearances(of: DSObjective(
            title: "Cut lead time", feeds: "Delivery", fraction: 0.6, statusText: "On track", tone: .good,
            keyResults: [DSFact(label: "Lead time", value: "3.2 days"), DSFact(label: "Target", value: "2 days")]
        ), width: 560)
    }

    @Test func thread() {
        assertAppearances(of: DSThread("Conversation", messages: [
            DSThreadMessage(id: "1", author: "Sam Okafor", when: "15 Dec, 09:30", text: "The ledger vendor missed the date.", isOwn: true, spoken: "Sam Okafor, 15 Dec, 09:30"),
            DSThreadMessage(id: "2", author: "Morgan Ellis", when: "15 Dec, 10:05", text: "Acknowledged. Who needs to be told?", isOwn: false, spoken: "Morgan Ellis, 15 Dec, 10:05"),
        ]), width: 560)
    }

    @Test func accountRows() {
        assertAppearances(of: DSRowList {
            DSAccountRow(name: "Sam Okafor", detail: "Engineering manager · Payments", isLoading: false)
            DSAccountRow(name: "Ines Rao", detail: "Engineering manager · Identity", isLoading: true)
        }, width: 480)
    }

    @Test func sidebarFooter() {
        assertAppearances(of: DSUserFooter(
            name: "Morgan Ellis", detail: "Head of Engineering · 4 teams", switchTitle: "Switch account", onSwitch: {}
        ), width: 260)
    }

    @Test func messagesAndLoading() {
        assertAppearances(of: VStack {
            DSLoadingBlock("Loading")
            DSMessage("Something went wrong.") { DSButton("Try again", kind: .secondary, action: {}) }
        })
    }

    @Test func boardCards() {
        assertAppearances(of: VStack {
            DSBoardCard("Export refunds") {}
            DSBoardCard("Export refunds", isSelected: true) {}
            DSBoardCard("Export refunds", tone: .bad) {}
            DSBoardCard("Export refunds", tone: .bad, isSelected: true) {}
        }, width: 170)
    }

    @Test func tableLinks() {
        assertAppearances(of: VStack(alignment: .leading) {
            DSTableLink("Ledger migration") {}
            DSTableLink("Ledger migration", isSelected: true) {}
        }, width: 150)
    }

    @Test func roadmap() {
        func bar(_ id: String, _ title: String, _ start: Double, _ end: Double, _ tone: DSTone) -> DSRoadmapBar {
            DSRoadmapBar(id: id, title: title, spoken: title, start: start, end: end, tone: tone)
        }
        assertAppearances(of: DSRoadmap(
            months: [DSRoadmapMonth(id: 0, label: "Dec", position: 0), DSRoadmapMonth(id: 1, label: "Jan", position: 0.5)],
            lanes: [
                DSRoadmapLane(id: "a", label: "Data", bars: [bar("a", "Reporting rebuild", 0, 0.9, .neutral)]),
                DSRoadmapLane(id: "b", label: "Identity", bars: [bar("b", "Passkeys, 2 weeks late", 0.1, 1, .warn)]),
            ]
        ), width: 420)
    }
}

private struct FormExample: View {
    var text = ""
    var choice: Int?
    var textError: LocalizedStringResource?
    var choiceError: LocalizedStringResource?
    var failure: LocalizedStringResource?
    @FocusState private var isFocused: Bool

    var body: some View {
        let day = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 17))!
        DSFormSheet("Add action", cancel: "Cancel", save: "Add action", failure: failure, onCancel: {}, onSave: {}) {
            DSFormTextField("Action", prompt: "What needs doing?", text: .constant(text), error: textError, isFocused: $isFocused)
            DSFormMenu("Area", prompt: "Choose an area", selection: .constant(choice), options: [(1, "Finance"), (2, "People")], error: choiceError)
            DSFormDate("Due", selection: .constant(day), earliest: day)
        }
    }
}
