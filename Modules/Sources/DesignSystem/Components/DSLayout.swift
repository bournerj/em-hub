import SwiftUI

/// The standard screen body: scrolls, with the page padding and surface colour.
public struct DSScreen<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.x24) { content }
                .padding(.horizontal, DSSpacing.x28)
                .padding(.vertical, DSSpacing.x24)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minWidth: DSSize.contentMinWidth)
        .background(DSColor.surface)
    }
}

/// A row of stats that share the width equally.
public struct DSStatStrip<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        HStack(alignment: .top, spacing: DSSpacing.x16) { content }
    }
}

/// The side panel that holds the details of the selected item.
public struct DSDetailPanel<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.x16) { content }
                .padding(DSSpacing.x20)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(DSColor.subtle)
        .inspectorColumnWidth(min: DSSize.panelMinWidth, ideal: DSSize.panelWidth, max: DSSize.panelMaxWidth)
    }
}

/// A message with an optional action, for when something could not load.
public struct DSMessage<Action: View>: View {
    private let text: LocalizedStringResource
    private let action: Action

    public init(_ text: LocalizedStringResource, @ViewBuilder action: () -> Action) {
        self.text = text
        self.action = action()
    }

    public var body: some View {
        VStack(spacing: DSSpacing.x12) {
            DSStatusText(String(localized: text), tone: .bad)
            action
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DSSpacing.x32)
    }
}

/// Centres a loading message in the space a list will fill.
public struct DSLoadingBlock: View {
    private let label: LocalizedStringResource

    public init(_ label: LocalizedStringResource) {
        self.label = label
    }

    public var body: some View {
        DSLoading(label)
            .frame(maxWidth: .infinity)
            .padding(.vertical, DSSpacing.x32)
    }
}

/// A list of rows stacked with no gap, each row drawing its own divider.
public struct DSRowList<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: 0) { content }
    }
}
