import SwiftUI

/// A bar chart of one value per day, with the last bar optionally marked as a
/// spike. It is one element for VoiceOver, which reads the title and the
/// summary, because eighteen separate bars would say nothing.
public struct DSBarChart: View {
    private let title: String
    private let values: [Double]
    private let startLabel: String
    private let endLabel: String
    private let endTone: DSTone
    private let summary: String
    private let height: CGFloat

    /// - Parameters:
    ///   - values: One value per bar, oldest first. Bars are scaled to the largest.
    ///   - endLabel: Text under the last bar. With a tone other than neutral the
    ///     last bar takes that tone's colour, and the label gets its symbol.
    ///   - summary: What VoiceOver reads after the title, in words.
    public init(
        title: String, values: [Double], startLabel: String, endLabel: String,
        endTone: DSTone = .neutral, summary: String, height: CGFloat = 160
    ) {
        self.title = title
        self.values = values
        self.startLabel = startLabel
        self.endLabel = endLabel
        self.endTone = endTone
        self.summary = summary
        self.height = height
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.x8) {
            Text(title).dsTextStyle(.headline)
            bars
                .frame(height: height)
                .overlay(alignment: .bottom) { DSRule() }
            HStack {
                Text(startLabel).dsTextStyle(.caption, .secondary)
                Spacer()
                if endTone == .neutral {
                    Text(endLabel).dsTextStyle(.caption, .secondary)
                } else {
                    DSStatusText(endLabel, tone: endTone)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(summary)
    }

    private var bars: some View {
        GeometryReader { proxy in
            let largest = max(values.max() ?? 1, 1)
            HStack(alignment: .bottom, spacing: DSSpacing.x12) {
                ForEach(Array(values.enumerated()), id: \.offset) { index, value in
                    Rectangle()
                        .fill(index == values.count - 1 && endTone != .neutral ? DSColor.red : DSColor.navy)
                        .frame(height: proxy.size.height * value / largest)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
    }
}
