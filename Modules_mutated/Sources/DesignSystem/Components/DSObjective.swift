import SwiftUI

/// A horizontal bar showing how far something has got. It is decoration: the
/// figure and status beside it carry the meaning for VoiceOver.
struct DSProgressBar: View {
    let fraction: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(DSColor.line)
                Capsule()
                    .fill(DSColor.navy)
                    .frame(width: proxy.size.width * min(max(fraction, 0), 1))
            }
        }
        .frame(height: DSSize.progress)
        .accessibilityHidden(true)
    }
}

/// One objective: its title, what it feeds, a progress bar and status on the
/// left, and its key results on the right. VoiceOver reads the title, the
/// parent, then the status line, then each key result.
public struct DSObjective: View {
    private let title: String
    private let feeds: String
    private let fraction: Double
    private let statusText: String
    private let tone: DSTone
    private let keyResults: [DSFact]

    /// - Parameters:
    ///   - feeds: The company objective this one contributes to, already worded.
    ///   - fraction: Progress from 0 to 1.
    ///   - statusText: The figure and status, such as "72% · On track".
    public init(title: String, feeds: String, fraction: Double, statusText: String, tone: DSTone, keyResults: [DSFact]) {
        self.title = title
        self.feeds = feeds
        self.fraction = fraction
        self.statusText = statusText
        self.tone = tone
        self.keyResults = keyResults
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(DSColor.ink).frame(height: DSSize.rule)
            HStack(alignment: .top, spacing: DSSpacing.x32) {
                VStack(alignment: .leading, spacing: DSSpacing.x8) {
                    Text(title).dsTextStyle(.title3).accessibilityAddTraits(.isHeader)
                    Text(feeds).dsTextStyle(.callout, .secondary)
                    DSProgressBar(fraction: fraction)
                    DSStatusText(statusText, tone: tone)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                DSFactList(keyResults)
                    .frame(maxWidth: .infinity)
            }
            .padding(.vertical, DSSpacing.x20)
        }
    }
}
