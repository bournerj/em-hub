import AppKit
import ScreenTesting
import SwiftUI
import Testing

@testable import DesignSystem

struct PointerTests {
    @Test func waitsUntilTheButtonIsLetGo() async {
        var looks = 0
        await DSPointer.waitUntilReleased {
            looks += 1
            return looks < 3
        }
        #expect(looks == 3)
    }

    @Test func stopsWaitingWhenItIsCancelled() async {
        let waiting = Task { await DSPointer.waitUntilReleased { true } }
        waiting.cancel()
        await waiting.value
    }

    /// Compared with what the Mac says, as someone may be using the mouse while this runs.
    @Test func knowsWhetherTheButtonIsDown() {
        #expect(DSPointer.isPressed == (NSEvent.pressedMouseButtons > 0))
    }
}

struct FormMenuTests {
    private func choices(whenChosen choice: Int?) async throws -> [String] {
        let menu = DSFormMenu(
            "Area", prompt: "Choose an area", selection: .constant(choice), options: [(1, "Finance"), (2, "People")]
        )
        return try await HostedScreen(menu).choices(from: "Area")
    }

    /// Once something is chosen, choosing nothing is no longer on offer.
    @Test func thePromptIsOnlyThereUntilSomethingIsChosen() async throws {
        #expect(try await choices(whenChosen: nil) == ["Choose an area", "Finance", "People"])
        #expect(try await choices(whenChosen: 2) == ["Finance", "People"])
    }
}

struct SidebarPinningTests {
    /// The same arrangement as the app's window: a sidebar beside the screen.
    @Test func theSidebarCannotBeDraggedShutButOtherPanelsStillCan() async throws {
        let split = NSSplitViewController()
        // SwiftUI puts the split view inside a controller of its own.
        let root = NSViewController()
        root.view = NSView(frame: NSRect(x: 0, y: 0, width: 900, height: 600))
        root.addChild(split)
        split.view.frame = root.view.bounds
        root.view.addSubview(split.view)
        let sidebar = NSSplitViewItem(sidebarWithViewController: NSHostingController(rootView: Color.clear.dsPinnedSidebar()))
        let panel = NSSplitViewItem(inspectorWithViewController: NSViewController())
        split.addSplitViewItem(sidebar)
        split.addSplitViewItem(NSSplitViewItem(viewController: NSViewController()))
        split.addSplitViewItem(panel)
        #expect(sidebar.canCollapse && panel.canCollapse)
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 900, height: 600), styleMask: [.titled], backing: .buffered, defer: true)
        window.contentViewController = root
        let deadline = ContinuousClock.now + .seconds(5)
        while sidebar.canCollapse, ContinuousClock.now < deadline {
            window.layoutIfNeeded()
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(!sidebar.canCollapse)
        #expect(panel.canCollapse)
    }
}

struct AppearanceTests {
    /// The tint can't be read back, so compare what is drawn.
    @Test func theAppIsTintedWithTheAccentColour() throws {
        func pixels(_ view: some View) throws -> Data {
            let renderer = ImageRenderer(content: view.frame(width: 20, height: 20))
            let image = try #require(renderer.cgImage)
            return try #require(image.dataProvider?.data) as Data
        }
        #expect(try pixels(Rectangle().fill(.tint).dsAppearance()) == pixels(Rectangle().fill(DSColor.accentFill)))
        #expect(try pixels(Rectangle().fill(.tint).dsAppearance()) != pixels(Rectangle().fill(DSColor.sidebar)))
    }

    @Test func aChartWithNoBarsCanStillBeDrawn() {
        let chart = DSBarChart(title: "Cost", values: [], startLabel: "", endLabel: "", endTone: .neutral, summary: "No figures")
        #expect(HostedScreen(chart).spoken.contains("No figures"))
    }
}

struct SpokenComponentTests {
    private func spoken(_ view: some View) -> String { HostedScreen(view).spoken }

    /// The symbol and colour beside a figure can't be the only sign that it is bad.
    @Test func aFigureSaysWhetherItNeedsAttention() {
        func stat(_ caption: String, _ tone: DSTone) -> String {
            spoken(DSStat(label: "Uptime", value: "99.8%", caption: caption, tone: tone))
        }
        #expect(stat("Below target", .bad).contains("Uptime, 99.8%: Urgent, Below target"))
        #expect(stat("Falling", .warn).contains("Uptime, 99.8%: Needs attention, Falling"))
        #expect(stat("On target", .good).contains("Uptime, 99.8%: Good, On target"))
        #expect(stat("Target 99.9%", .neutral).contains("Uptime, 99.8%: Target 99.9%"))
        // Nothing to say, so no warning on its own either.
        #expect(!stat("", .warn).contains("Needs attention"))
    }

    @Test func aFigureThatHasNotArrivedSaysSo() {
        #expect(spoken(DSStat(loadingLabel: "Cost")).contains("Cost, loading"))
        #expect(!spoken(DSStat(label: "Cost", value: "£3", caption: "")).contains("loading"))
    }

    @Test func aRowSaysWhoHasItAndHowLongItHasWaited() {
        func row(owner: String, age: String) -> String {
            spoken(DSAttentionRow(badge: "Watch", badgeTone: .amber, title: "T", detail: "D", owner: owner, age: age, isSelected: false))
        }
        #expect(row(owner: "Ines Rao", age: "1 day").contains("Watch. T. D: Ines Rao. Waiting 1 day"))
        #expect(row(owner: "", age: "1 day").contains("Watch. T. D: Waiting 1 day"))
    }

    @Test func onlyTheChosenThingIsSelected() throws {
        for isSelected in [true, false] {
            let row = DSAttentionRow(badge: "B", badgeTone: .red, title: "Choose me", detail: "", owner: "", age: "", isSelected: isSelected)
            #expect(try HostedScreen(row).control("Choose me").isSelected == isSelected)
            #expect(try HostedScreen(DSBoardCard("Choose me", isSelected: isSelected) {}).control("Choose me").isSelected == isSelected)
            #expect(try HostedScreen(DSTableLink("Choose me", isSelected: isSelected) {}).control("Choose me").isSelected == isSelected)
        }
    }
}
