import SwiftUI

/// The top of a detail panel: a small coloured line, the title, and a close button.
public struct DSInspectorHeader: View {
    private let eyebrow: String
    private let eyebrowTone: DSTone
    private let title: String
    private let onClose: () -> Void

    public init(eyebrow: String, eyebrowTone: DSTone, title: String, onClose: @escaping () -> Void) {
        self.eyebrow = eyebrow
        self.eyebrowTone = eyebrowTone
        self.title = title
        self.onClose = onClose
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.x8) {
            HStack(alignment: .firstTextBaseline) {
                DSStatusText(eyebrow, tone: eyebrowTone)
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark").dsTextStyle(.callout, .secondary)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(Text(DSStrings.panelClose))
            }
            Text(title)
                .dsTextStyle(.title3)
                .accessibilityAddTraits(.isHeader)
        }
    }
}

/// A label and its value, for the facts about the item in a detail panel.
public struct DSFact: Identifiable, Sendable {
    public let label: String
    public let value: String
    public var id: String { label }

    public init(label: LocalizedStringResource, value: String) {
        self.label = String(localized: label)
        self.value = value
    }

    /// For a label that comes from data, such as a key result's title.
    public init(label: String, value: String) {
        self.label = label
        self.value = value
    }
}

/// A list of facts, one per line, divided by hairlines.
public struct DSFactList: View {
    private let facts: [DSFact]

    public init(_ facts: [DSFact]) {
        self.facts = facts
    }

    public var body: some View {
        VStack(spacing: 0) {
            ForEach(facts) { fact in
                HStack(alignment: .firstTextBaseline) {
                    Text(fact.label).dsTextStyle(.callout, .secondary)
                    Spacer()
                    Text(fact.value).dsTextStyle(.callout).multilineTextAlignment(.trailing)
                }
                .padding(.vertical, DSSpacing.x8)
                .accessibilityElement(children: .combine)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(DSColor.line).frame(height: DSSize.hairline)
                }
            }
        }
        .overlay(alignment: .top) {
            Rectangle().fill(DSColor.line).frame(height: DSSize.hairline)
        }
    }
}

/// A titled box for typing a few lines of text.
public struct DSNoteField: View {
    private let title: LocalizedStringResource
    private let prompt: LocalizedStringResource
    @Binding private var text: String

    public init(_ title: LocalizedStringResource, prompt: LocalizedStringResource, text: Binding<String>) {
        self.title = title
        self.prompt = prompt
        self._text = text
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.x8) {
            Text(title).dsTextStyle(.bodyStrong)
            TextEditor(text: $text)
                .dsTextStyle(.body)
                .scrollContentBackground(.hidden)
                .padding(DSSpacing.x4)
                .frame(minHeight: DSSize.noteField)
                .background(DSColor.surface, in: RoundedRectangle(cornerRadius: DSRadius.medium))
                .overlay {
                    RoundedRectangle(cornerRadius: DSRadius.medium)
                        .strokeBorder(DSColor.controlBorder, lineWidth: DSSize.hairline)
                }
                .overlay(alignment: .topLeading) {
                    if text.isEmpty {
                        Text(prompt)
                            .dsTextStyle(.body, .secondary)
                            .padding(DSSpacing.x8)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .accessibilityLabel(Text(title))
        }
    }
}
