import SwiftUI

/// A section title with a short note on the right and a rule underneath.
public struct DSSectionHeader: View {
    private let title: LocalizedStringResource
    private let meta: String

    public init(_ title: LocalizedStringResource, meta: String = "") {
        self.title = title
        self.meta = meta
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.x8) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).dsTextStyle(.headline).accessibilityAddTraits(.isHeader)
                Spacer()
                if !meta.isEmpty {
                    Text(meta).dsTextStyle(.callout, .secondary)
                }
            }
            Rectangle().fill(DSColor.ink).frame(height: DSSize.rule)
        }
    }
}
