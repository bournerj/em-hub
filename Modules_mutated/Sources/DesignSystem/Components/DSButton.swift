import SwiftUI

public enum DSButtonKind {
    case primary, secondary
}

/// A button. While `isLoading` it shows a spinner and ignores clicks, so a slow
/// action cannot be started twice.
public struct DSButton: View {
    private let title: LocalizedStringResource
    private let kind: DSButtonKind
    private let isLoading: Bool
    private let action: () -> Void

    public init(_ title: LocalizedStringResource, kind: DSButtonKind = .primary, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.kind = kind
        self.isLoading = isLoading
        self.action = action
    }

    public var body: some View {
        let button = Button(action: action) {
            HStack(spacing: DSSpacing.x8) {
                if isLoading { ProgressView().controlSize(.small) }
                Text(title)
            }
        }
        .buttonStyle(DSButtonStyle(kind: kind))
        .disabled(isLoading)
        if isLoading {
            button.accessibilityValue(Text(DSStrings.inProgress))
        } else {
            button
        }
    }
}

private struct DSButtonStyle: ButtonStyle {
    let kind: DSButtonKind

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: DSRadius.medium)
        configuration.label
            .dsTextStyle(.callout, kind == .primary ? .onAccent : .primary)
            .padding(.horizontal, DSSpacing.x12)
            .frame(minHeight: DSSize.control)
            .background(kind == .primary ? DSColor.accentFill : DSColor.surface, in: shape)
            .overlay {
                if kind == .secondary {
                    shape.strokeBorder(DSColor.controlBorder, lineWidth: DSSize.hairline)
                }
            }
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(shape)
    }
}
