import SwiftUI

public enum DSBadgeTone {
    case neutral, navy, red, amber

    var textRole: DSTextRole {
        switch self {
        case .neutral: .secondary
        case .navy: .accent
        case .red: .bad
        case .amber: .warn
        }
    }

    var tint: Color {
        switch self {
        case .neutral: DSColor.subtle
        case .navy: DSColor.navyTint
        case .red: DSColor.redTint
        case .amber: DSColor.amberTint
        }
    }
}

/// A small label such as "Now" or "Escalated". The word carries the meaning;
/// the colour only adds to it.
public struct DSBadge: View {
    private let text: LocalizedStringResource
    private let tone: DSBadgeTone

    public init(_ text: LocalizedStringResource, tone: DSBadgeTone) {
        self.text = text
        self.tone = tone
    }

    public var body: some View {
        Text(text)
            .dsTextStyle(.captionStrong, tone.textRole)
            .padding(.horizontal, DSSpacing.x8)
            .padding(.vertical, DSSpacing.x2)
            .background(tone.tint, in: RoundedRectangle(cornerRadius: DSRadius.small))
    }
}
