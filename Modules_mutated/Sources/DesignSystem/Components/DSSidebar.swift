import SwiftUI

/// A sidebar row: an icon, a name, and an optional count.
public struct DSSidebarLabel: View {
    private let title: LocalizedStringResource
    private let icon: DSIcon
    private let count: Int

    public init(_ title: LocalizedStringResource, icon: DSIcon, count: Int = 0) {
        self.title = title
        self.icon = icon
        self.count = count
    }

    public var body: some View {
        Label { Text(title) } icon: { Image(systemName: icon.systemName) }
            .badge(count)
    }
}

/// Who is signed in, at the foot of the sidebar, with a way to switch account.
public struct DSUserFooter: View {
    private let name: String
    private let detail: String
    private let switchTitle: LocalizedStringResource
    private let onSwitch: () -> Void

    public init(name: String, detail: String, switchTitle: LocalizedStringResource, onSwitch: @escaping () -> Void) {
        self.name = name
        self.detail = detail
        self.switchTitle = switchTitle
        self.onSwitch = onSwitch
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.x8) {
            VStack(alignment: .leading, spacing: DSSpacing.x2) {
                Text(name).dsTextStyle(.bodyStrong)
                Text(detail).dsTextStyle(.callout, .secondary)
            }
            .accessibilityElement(children: .combine)
            Button(action: onSwitch) { Text(switchTitle).dsTextStyle(.callout, .accent) }
                .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DSSpacing.x12)
    }
}

/// One account on the sign-in screen: a name, what they do, and a spinner while
/// signing in as them. VoiceOver reads it as a single button.
public struct DSAccountRow: View {
    private let name: String
    private let detail: String
    private let isLoading: Bool

    public init(name: String, detail: String, isLoading: Bool) {
        self.name = name
        self.detail = detail
        self.isLoading = isLoading
    }

    public var body: some View {
        HStack(spacing: DSSpacing.x16) {
            VStack(alignment: .leading, spacing: DSSpacing.x2) {
                Text(name).dsTextStyle(.bodyStrong)
                Text(detail).dsTextStyle(.callout, .secondary)
            }
            Spacer()
            if isLoading { ProgressView().controlSize(.small) }
        }
        .padding(.vertical, DSSpacing.x12)
        .padding(.horizontal, DSSpacing.x8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) {
            Rectangle().fill(DSColor.line).frame(height: DSSize.hairline)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityValue(detail)
        .accessibilityAddTraits(.isButton)
    }
}

extension View {
    /// The sidebar's own colour, for the window's sidebar list.
    public func dsSidebarStyle() -> some View {
        scrollContentBackground(.hidden)
            .background(DSColor.sidebar)
            .dsPinnedSidebar()
            .navigationSplitViewColumnWidth(min: DSSize.sidebarMinWidth, ideal: DSSize.sidebarWidth, max: DSSize.sidebarMaxWidth)
    }

    /// The app-wide tint (selection, links, focus). Apply once, at the root.
    public func dsAppearance() -> some View {
        tint(DSColor.accentFill)
    }
}
