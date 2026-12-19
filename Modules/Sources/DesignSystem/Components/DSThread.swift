import SwiftUI

/// One message in a conversation: who wrote it, when, and what they said.
public struct DSThreadMessage: Identifiable {
    public let id: String
    public let author: String
    let when: String
    let text: String
    public let isOwn: Bool
    let spoken: String

    /// - Parameters:
    ///   - isOwn: The viewer wrote it. Their messages sit in a tinted box.
    ///   - spoken: What VoiceOver reads as the label, such as "Sam Okafor, 15 Dec, 09:30".
    public init(id: String, author: String, when: String, text: String, isOwn: Bool, spoken: String) {
        self.spoken = spoken
        self.id = id
        self.author = author
        self.when = when
        self.text = text
        self.isOwn = isOwn
    }
}

/// A conversation, oldest message first. Each message is one element for
/// VoiceOver that reads the author and time, then the text.
public struct DSThread: View {
    private let title: LocalizedStringResource
    private let messages: [DSThreadMessage]

    public init(_ title: LocalizedStringResource, messages: [DSThreadMessage]) {
        self.title = title
        self.messages = messages
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.x8) {
            Text(title).dsTextStyle(.headline).accessibilityAddTraits(.isHeader)
            ForEach(messages) { message in
                VStack(alignment: .leading, spacing: DSSpacing.x2) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(message.author).dsTextStyle(.bodyStrong)
                        Spacer()
                        Text(message.when).dsTextStyle(.caption, .secondary)
                    }
                    Text(message.text).dsTextStyle(.body)
                }
                .padding(DSSpacing.x8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(message.isOwn ? DSColor.navyTint : Color.clear)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(DSColor.line).frame(height: DSSize.hairline)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(message.spoken)
                .accessibilityValue(message.text)
            }
        }
    }
}
