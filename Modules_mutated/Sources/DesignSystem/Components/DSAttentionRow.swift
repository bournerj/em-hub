import SwiftUI

/// One thing that needs the manager's attention: a level, what it is, who has
/// it and how long it has waited. VoiceOver reads it as a single item.
public struct DSAttentionRow: View {
    private let badge: LocalizedStringResource
    private let badgeTone: DSBadgeTone
    private let title: String
    private let detail: String
    private let owner: String
    private let age: String
    private let isSelected: Bool

    public init(
        badge: LocalizedStringResource,
        badgeTone: DSBadgeTone,
        title: String,
        detail: String,
        owner: String,
        age: String,
        isSelected: Bool
    ) {
        self.badge = badge
        self.badgeTone = badgeTone
        self.title = title
        self.detail = detail
        self.owner = owner
        self.age = age
        self.isSelected = isSelected
    }

    private var spokenWaiting: String {
        if age.isEmpty { return owner }
        return String(localized: owner.isEmpty ? DSStrings.rowWaiting(age) : DSStrings.rowOwnerWaiting(owner, age))
    }

    public var body: some View {
        HStack(spacing: DSSpacing.x16) {
            DSBadge(badge, tone: badgeTone)
                .frame(width: DSSize.badgeColumn, alignment: .leading)
            VStack(alignment: .leading, spacing: DSSpacing.x2) {
                Text(title).dsTextStyle(.bodyStrong)
                Text(detail).dsTextStyle(.callout, .secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(owner)
                .dsTextStyle(.callout, .secondary)
                .frame(width: DSSize.ownerColumn, alignment: .leading)
            Text(age)
                .dsTextStyle(.callout, .secondary)
                .frame(width: DSSize.ageColumn, alignment: .trailing)
        }
        .padding(.vertical, DSSpacing.x8)
        .padding(.horizontal, DSSpacing.x8)
        .background(isSelected ? DSColor.navyTint : Color.clear)
        .overlay(alignment: .bottom) {
            Rectangle().fill(DSColor.line).frame(height: DSSize.hairline)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(localized: DSStrings.rowSpoken(String(localized: badge), title, detail)))
        .accessibilityValue(spokenWaiting)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Makes a row, or any content, clickable without changing how it looks.
public struct DSRowButton<Content: View>: View {
    private let action: () -> Void
    private let content: Content

    public init(action: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.action = action
        self.content = content()
    }

    public var body: some View {
        Button(action: action) { content }.buttonStyle(.plain)
    }
}
