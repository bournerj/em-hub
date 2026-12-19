import SwiftUI

/// One headline number with a label and a status line. Shows a spinner while
/// its figure is loading. Stats share the width of the row they sit in.
public struct DSStat: View {
    private let label: LocalizedStringResource
    private let value: String
    private let caption: String
    private let tone: DSTone
    private let isLoading: Bool

    public init(label: LocalizedStringResource, value: String, caption: String, tone: DSTone = .neutral) {
        self.label = label
        self.value = value
        self.caption = caption
        self.tone = tone
        self.isLoading = false
    }

    /// A stat whose figure has not arrived yet.
    public init(loadingLabel label: LocalizedStringResource) {
        self.label = label
        self.value = ""
        self.caption = ""
        self.tone = .neutral
        self.isLoading = true
    }

    private var spokenLabel: String {
        let name = String(localized: label)
        return String(localized: isLoading ? DSStrings.statLoadingSpoken(name) : DSStrings.statSpoken(name, value))
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.x4) {
            Rectangle().fill(DSColor.ink).frame(height: DSSize.rule)
            Text(label).dsTextStyle(.callout, .secondary)
            if isLoading {
                DSLoading(DSStrings.loading)
            } else {
                Text(value).dsTextStyle(.figure)
                if !caption.isEmpty { DSStatusText(caption, tone: tone) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(spokenLabel)
        .accessibilityValue(isLoading ? "" : caption)
    }
}
