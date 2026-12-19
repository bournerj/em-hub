import DesignSystem
import SwiftUI
import Testing

@MainActor
struct TextSizeTests {
    /// macOS has no Dynamic Type, so the design system's fixed font sizes do not
    /// grow when the text size setting does. This records that gap. When text
    /// starts to scale, `withKnownIssue` fails, which is the prompt to delete it
    /// and make this an ordinary test.
    @Test func textGrowsWithTheTextSizeSetting() {
        let view = DSStatusText("Breached", tone: .bad)
        let normal = fittingSize(of: view, dynamicTypeSize: .large)
        let larger = fittingSize(of: view, dynamicTypeSize: .accessibility3)
        withKnownIssue("Fixed font sizes; the app has no text size setting yet") {
            #expect(larger.height > normal.height)
        }
    }
}
