import SwiftUI

/// The Paper file's `--text-*` and `--weight-*` tokens, in the system font
/// (SF Pro on Apple platforms).
///
/// macOS has no Dynamic Type, so these sizes are fixed. A text size setting
/// for the app is still to come.
public enum DSTextStyle {
    case caption, captionStrong, callout, body, bodyStrong, headline, title3, title2, title, figure

    var font: Font {
        switch self {
        case .caption: .system(size: 11, weight: .regular)
        case .captionStrong: .system(size: 11, weight: .semibold)
        case .callout: .system(size: 12, weight: .regular)
        case .body: .system(size: 13, weight: .regular)
        case .bodyStrong: .system(size: 13, weight: .semibold)
        case .headline: .system(size: 15, weight: .semibold)
        case .title3: .system(size: 17, weight: .semibold)
        case .title2: .system(size: 18, weight: .semibold)
        case .title: .system(size: 26, weight: .bold)
        case .figure: .system(size: 28, weight: .semibold)
        }
    }
}

/// What a piece of text is for, which decides its colour.
public enum DSTextRole {
    case primary, secondary, accent, good, warn, bad, onAccent

    var color: Color {
        switch self {
        case .primary: DSColor.ink
        case .secondary: DSColor.slate
        case .accent: DSColor.navy
        case .good: DSColor.green
        case .warn: DSColor.amber
        case .bad: DSColor.red
        case .onAccent: DSColor.onAccent
        }
    }
}

extension View {
    public func dsTextStyle(_ style: DSTextStyle, _ role: DSTextRole = .primary) -> some View {
        font(style.font).foregroundStyle(role.color)
    }
}
