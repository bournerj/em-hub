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
}

struct SidebarPinningTests {
    /// The same arrangement as the app's window: a sidebar beside the screen.
    @Test func theSidebarCannotBeDraggedShutButOtherPanelsStillCan() async throws {
        let split = NSSplitViewController()
        let sidebar = NSSplitViewItem(sidebarWithViewController: NSHostingController(rootView: Color.clear.dsPinnedSidebar()))
        let panel = NSSplitViewItem(inspectorWithViewController: NSViewController())
        split.addSplitViewItem(sidebar)
        split.addSplitViewItem(NSSplitViewItem(viewController: NSViewController()))
        split.addSplitViewItem(panel)
        #expect(sidebar.canCollapse && panel.canCollapse)
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 900, height: 600), styleMask: [.titled], backing: .buffered, defer: true)
        window.contentViewController = split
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
