import SwiftUI

/// A titled table: a heading with a short note, column headings over a rule,
/// then rows divided by hairlines. VoiceOver reads each row cell by cell and
/// announces the column headings first.
public struct DSTable<Rows: View>: View {
    private let title: Text
    private let meta: String
    private let columns: [LocalizedStringResource]
    private let rows: Rows

    /// - Parameters:
    ///   - meta: A short note on the right of the heading, such as "Oldest first".
    ///   - columns: One heading per column. The first column takes the spare width.
    ///   - rows: `DSTableRow`s.
    public init(
        _ title: LocalizedStringResource,
        meta: String = "",
        columns: [LocalizedStringResource],
        @ViewBuilder rows: () -> Rows
    ) {
        self.title = Text(title)
        self.meta = meta
        self.columns = columns
        self.rows = rows()
    }

    /// For a heading that comes from data, such as an objective's title,
    /// rather than from the app's own text.
    public init(
        heading: String,
        meta: String = "",
        columns: [LocalizedStringResource],
        @ViewBuilder rows: () -> Rows
    ) {
        self.title = Text(heading)
        self.meta = meta
        self.columns = columns
        self.rows = rows()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.x8) {
            HStack(alignment: .firstTextBaseline) {
                title.dsTextStyle(.headline).accessibilityAddTraits(.isHeader)
                Spacer()
                if !meta.isEmpty { Text(meta).dsTextStyle(.callout, .secondary) }
            }
            Grid(alignment: .leading, horizontalSpacing: DSSpacing.x16, verticalSpacing: 0) {
                GridRow {
                    ForEach(Array(columns.enumerated()), id: \.offset) { index, column in
                        Text(column)
                            .dsTextStyle(.captionStrong, .secondary)
                            .frame(maxWidth: index == 0 ? .infinity : nil, alignment: .leading)
                    }
                }
                .padding(.bottom, DSSpacing.x4)
                DSRule()
                rows
            }
        }
    }
}

/// One row of a `DSTable`. Put `DSTableText`, `DSTableStatus` or `DSTableLink`
/// cells inside, one per column.
public struct DSTableRow<Cells: View>: View {
    private let cells: Cells

    public init(@ViewBuilder cells: () -> Cells) {
        self.cells = cells()
    }

    public var body: some View {
        GridRow { cells }
            .padding(.vertical, DSSpacing.x8)
        DSHairline()
    }
}

/// A plain text cell.
public struct DSTableText: View {
    private let text: String
    private let secondary: Bool
    private let isFirstColumn: Bool

    /// - Parameters:
    ///   - secondary: Quieter text, for names and dates beside the main value.
    ///   - isFirstColumn: Set for the first column, which takes the spare width.
    public init(_ text: String, secondary: Bool = false, isFirstColumn: Bool = false) {
        self.text = text
        self.secondary = secondary
        self.isFirstColumn = isFirstColumn
    }

    public var body: some View {
        Text(text)
            .dsTextStyle(.body, secondary ? .secondary : .primary)
            .frame(maxWidth: isFirstColumn ? .infinity : nil, alignment: .leading)
    }
}

/// A cell that shows a status with its symbol and colour.
public struct DSTableStatus: View {
    private let text: String
    private let tone: DSTone

    public init(_ text: String, tone: DSTone) {
        self.text = text
        self.tone = tone
    }

    public var body: some View {
        DSStatusText(text, tone: tone)
    }
}

/// A first-column cell that opens something when clicked. The selected one is
/// bold, and VoiceOver announces it as selected.
public struct DSTableLink: View {
    private let text: String
    private let isSelected: Bool
    private let action: () -> Void

    public init(_ text: String, isSelected: Bool = false, action: @escaping () -> Void) {
        self.text = text
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(text)
                .dsTextStyle(isSelected ? .bodyStrong : .body, isSelected ? .accent : .primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct DSHairline: View {
    var body: some View {
        Rectangle().fill(DSColor.line).frame(height: DSSize.hairline)
            .accessibilityHidden(true)
    }
}

struct DSRule: View {
    var body: some View {
        Rectangle().fill(DSColor.ink).frame(height: DSSize.hairline)
            .accessibilityHidden(true)
    }
}

/// A cell with a text button, for something to do to the row. While `isWorking`
/// it shows a spinner and ignores clicks. `accessibilityLabel` says which row
/// it is for, such as "Reopen: Write the review".
public struct DSTableButton: View {
    private let title: LocalizedStringResource
    private let accessibilityLabel: String
    private let isWorking: Bool
    private let action: () -> Void

    public init(_ title: LocalizedStringResource, accessibilityLabel: String, isWorking: Bool, action: @escaping () -> Void) {
        self.title = title
        self.accessibilityLabel = accessibilityLabel
        self.isWorking = isWorking
        self.action = action
    }

    public var body: some View {
        let button = Button(action: action) {
            HStack(spacing: DSSpacing.x4) {
                if isWorking { ProgressView().controlSize(.small) }
                Text(title).dsTextStyle(.body, .accent)
            }
            .frame(minHeight: DSSize.control)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isWorking)
        .accessibilityLabel(accessibilityLabel)
        if isWorking {
            button.accessibilityValue(Text(DSStrings.inProgress))
        } else {
            button
        }
    }
}
