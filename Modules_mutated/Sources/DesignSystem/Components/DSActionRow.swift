import SwiftUI

/// One action in a to-do list: a tick circle, what to do, where it came from
/// and when it is due. The circle is a button with its own VoiceOver label,
/// and the rest reads as one line.
public struct DSActionRow: View {
    private let title: String
    private let source: String
    private let dueText: String
    private let tone: DSTone
    private let completeLabel: String
    private let isCompleting: Bool
    private let onComplete: () -> Void

    /// - Parameters:
    ///   - completeLabel: What VoiceOver says for the circle, such as "Mark done: Write the review".
    ///   - isCompleting: Shows a spinner in place of the circle while saving.
    public init(
        title: String, source: String, dueText: String, tone: DSTone,
        completeLabel: String, isCompleting: Bool, onComplete: @escaping () -> Void
    ) {
        self.title = title
        self.source = source
        self.dueText = dueText
        self.tone = tone
        self.completeLabel = completeLabel
        self.isCompleting = isCompleting
        self.onComplete = onComplete
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: DSSpacing.x12) {
                Button(action: onComplete) {
                    Group {
                        if isCompleting {
                            ProgressView().controlSize(.small)
                        } else {
                            Image(systemName: "circle").imageScale(.large)
                        }
                    }
                    .frame(width: DSSize.checkbox, height: DSSize.checkbox)
                }
                .buttonStyle(.plain)
                .disabled(isCompleting)
                .accessibilityLabel(completeLabel)

                HStack(spacing: DSSpacing.x16) {
                    Text(title)
                        .dsTextStyle(.body)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(source)
                        .dsTextStyle(.body, .secondary)
                        .frame(width: DSSize.areaColumn, alignment: .leading)
                    DSStatusText(dueText, tone: tone)
                        .frame(width: DSSize.dueColumn, alignment: .trailing)
                }
                .accessibilityElement(children: .combine)
            }
            .padding(.vertical, DSSpacing.x12)
            DSHairline()
        }
    }
}
