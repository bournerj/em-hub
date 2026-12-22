import SwiftUI

/// How a status reads. Colour is never the only signal: good, needs-attention
/// and urgent each also have a symbol and a spoken prefix for VoiceOver.
public enum DSTone {
    case neutral, good, warn, bad

    var textRole: DSTextRole {
        switch self {
        case .neutral: .secondary
        case .good: .good
        case .warn: .warn
        case .bad: .bad
        }
    }

    var symbol: String? {
        switch self {
        case .neutral: nil
        case .good: "checkmark"
        case .warn: "circle.fill"
        case .bad: "triangle.fill"
        }
    }

    var spokenPrefix: LocalizedStringResource? {
        switch self {
        case .neutral: nil
        case .good: DSStrings.statusGood
        case .warn: DSStrings.statusWarn
        case .bad: DSStrings.statusBad
        }
    }

    /// How VoiceOver reads `text` in this tone, such as "Urgent, 3 hours left".
    func spoken(_ text: String) -> String {
        guard let spokenPrefix, !text.isEmpty else { return text }
        return String(localized: DSStrings.statusSpoken(String(localized: spokenPrefix), text))
    }
}

/// A short status line: a symbol, then text, in the colour of its tone.
public struct DSStatusText: View {
    private let text: String
    private let tone: DSTone

    public init(_ text: String, tone: DSTone = .neutral) {
        self.text = text
        self.tone = tone
    }

    public var body: some View {
        HStack(spacing: DSSpacing.x4) {
            if let symbol = tone.symbol {
                Image(systemName: symbol)
                    .imageScale(.small)
                    .accessibilityHidden(true)
            }
            Text(text)
        }
        .dsTextStyle(.callout, tone.textRole)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tone.spoken(text))
    }
}
