import SwiftUI

/// One bar on a roadmap, placed by its start and end as fractions of the whole
/// time span (0 is the left edge, 1 the right).
public struct DSRoadmapBar: Identifiable {
    public let id: String
    let title: String
    let spoken: String
    let start: Double
    let end: Double
    let tone: DSTone

    /// - Parameters:
    ///   - spoken: What VoiceOver reads, such as "Reporting rebuild, 15 December to 31 March".
    ///   - tone: Anything but neutral shows the bar in a warning colour with its symbol.
    public init(id: String, title: String, spoken: String, start: Double, end: Double, tone: DSTone) {
        self.id = id
        self.title = title
        self.spoken = spoken
        self.start = min(max(start, 0), 1)
        self.end = min(max(end, 0), 1)
        self.tone = tone
    }
}

/// A row of the roadmap: a team's name and its bars.
public struct DSRoadmapLane: Identifiable {
    public let id: String
    let label: String
    let bars: [DSRoadmapBar]

    public init(id: String, label: String, bars: [DSRoadmapBar]) {
        self.id = id
        self.label = label
        self.bars = bars
    }
}

/// A month label at its place on the axis.
public struct DSRoadmapMonth: Identifiable {
    public let id: Int
    let label: String
    let position: Double

    public init(id: Int, label: String, position: Double) {
        self.id = id
        self.label = label
        self.position = min(max(position, 0), 1)
    }
}

/// A roadmap: months along the top, one lane per team, bars for what each team
/// is building. Each lane is one element for VoiceOver that reads the team and
/// then each bar.
public struct DSRoadmap: View {
    private let months: [DSRoadmapMonth]
    private let lanes: [DSRoadmapLane]

    public init(months: [DSRoadmapMonth], lanes: [DSRoadmapLane]) {
        self.months = months
        self.lanes = lanes
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Color.clear.frame(width: DSSize.laneLabel)
                axis
            }
            Rectangle().fill(DSColor.ink).frame(height: DSSize.rule)
            ForEach(lanes) { lane in
                HStack(spacing: 0) {
                    Text(lane.label)
                        .dsTextStyle(.body)
                        .frame(width: DSSize.laneLabel, alignment: .leading)
                    track(lane)
                }
                .frame(height: DSSize.lane)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(lane.label)
                .accessibilityValue(lane.bars.map(\.spoken).formatted(.list(type: .and)))
                DSHairline()
            }
        }
    }

    private var axis: some View {
        GeometryReader { proxy in
            ForEach(months) { month in
                Text(month.label)
                    .dsTextStyle(.caption, .secondary)
                    .position(x: proxy.size.width * month.position + DSSpacing.x16, y: DSSpacing.x8)
            }
        }
        .frame(height: DSSpacing.x20)
        .accessibilityHidden(true)
    }

    private func track(_ lane: DSRoadmapLane) -> some View {
        GeometryReader { proxy in
            ForEach(lane.bars) { bar in
                let width = max(proxy.size.width * (bar.end - bar.start), DSSpacing.x24)
                RoundedRectangle(cornerRadius: DSRadius.small)
                    .fill(bar.tone == .neutral ? DSColor.navyTint : DSColor.amberTint)
                    .frame(width: width, height: DSSize.control)
                    .overlay(alignment: .leading) {
                        if bar.tone == .neutral {
                            Text(bar.title).dsTextStyle(.callout, .accent).padding(.horizontal, DSSpacing.x8)
                        } else {
                            DSStatusText(bar.title, tone: bar.tone).padding(.horizontal, DSSpacing.x8)
                        }
                    }
                    .position(x: proxy.size.width * bar.start + width / 2, y: proxy.size.height / 2)
            }
        }
    }
}
