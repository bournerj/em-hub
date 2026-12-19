import SwiftUI

/// A small spinner with a label, for anything that might take a moment.
/// VoiceOver reads the label.
public struct DSLoading: View {
    private let label: LocalizedStringResource

    public init(_ label: LocalizedStringResource) {
        self.label = label
    }

    public var body: some View {
        HStack(spacing: DSSpacing.x8) {
            ProgressView().controlSize(.small)
            Text(label).dsTextStyle(.callout, .secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(label))
    }
}
