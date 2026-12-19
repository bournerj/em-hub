import SwiftUI

/// A row of board columns, such as a sprint's To do, In progress, In review
/// and Done.
public struct DSBoard<Columns: View>: View {
    private let columns: Columns

    public init(@ViewBuilder columns: () -> Columns) {
        self.columns = columns()
    }

    public var body: some View {
        HStack(alignment: .top, spacing: DSSpacing.x12) { columns }
    }
}

/// One column of a `DSBoard`: a title over a stack of cards. VoiceOver treats
/// it as a group named after the title.
public struct DSBoardColumn<Cards: View>: View {
    private let title: LocalizedStringResource
    private let cards: Cards

    public init(_ title: LocalizedStringResource, @ViewBuilder cards: () -> Cards) {
        self.title = title
        self.cards = cards()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.x8) {
            Text(title).dsTextStyle(.callout).fontWeight(.semibold)
                .accessibilityAddTraits(.isHeader)
            cards
        }
        .padding(DSSpacing.x12)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(DSColor.subtle, in: RoundedRectangle(cornerRadius: DSRadius.large))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(title))
    }
}

/// A card in a board column. Choosing it opens something. A card in a bad tone
/// shows its symbol and colour, and VoiceOver says it is urgent.
public struct DSBoardCard: View {
    private let text: String
    private let tone: DSTone
    private let isSelected: Bool
    private let action: () -> Void

    public init(_ text: String, tone: DSTone = .neutral, isSelected: Bool = false, action: @escaping () -> Void) {
        self.text = text
        self.tone = tone
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            label
                .padding(.horizontal, DSSpacing.x12)
                .padding(.vertical, DSSpacing.x8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(DSColor.surface, in: RoundedRectangle(cornerRadius: DSRadius.medium))
                .overlay(
                    RoundedRectangle(cornerRadius: DSRadius.medium)
                        .stroke(isSelected ? DSColor.navy : DSColor.line, lineWidth: isSelected ? DSSize.rule : DSSize.hairline)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var label: some View {
        if tone == .neutral {
            Text(text).dsTextStyle(isSelected ? .bodyStrong : .callout, isSelected ? .accent : .primary)
        } else {
            DSStatusText(text, tone: tone)
        }
    }
}
