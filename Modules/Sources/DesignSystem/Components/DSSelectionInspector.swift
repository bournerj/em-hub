import SwiftUI

#if os(macOS)
import AppKit
#endif

/// The mouse button.
enum DSPointer {
    static var isPressed: Bool {
        #if os(macOS)
        NSEvent.pressedMouseButtons != 0
        #else
        false
        #endif
    }

    /// Waits for the mouse button to be let go. Returns at once if it isn't down.
    static func waitUntilReleased(isPressed: () -> Bool = { DSPointer.isPressed }) async {
        while isPressed(), !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(50))
        }
    }
}

private struct DSSelectionInspector<Panel: View>: ViewModifier {
    let hasSelection: Bool
    let onDismiss: () -> Void
    let panel: () -> Panel

    @State private var isOpen = false
    @State private var pendingDismiss: Task<Void, Never>?

    func body(content: Content) -> some View {
        content
            .inspector(isPresented: $isOpen, content: panel)
            .onChange(of: hasSelection, initial: true) { _, has in
                if has { pendingDismiss?.cancel() }
                isOpen = has
            }
            .onChange(of: isOpen) { _, open in
                pendingDismiss?.cancel()
                guard !open, hasSelection else { return }
                // The panel was dragged shut. The selection stays until the
                // mouse button is let go, so dragging back brings it back.
                pendingDismiss = Task {
                    await DSPointer.waitUntilReleased()
                    if !Task.isCancelled, !isOpen { onDismiss() }
                }
            }
    }
}

extension View {
    /// A detail panel that shows while something is selected. Dragging it shut
    /// clears the selection only once the mouse is released, so it can be dragged
    /// back open without losing what was selected.
    public func dsInspector<Panel: View>(
        hasSelection: Bool,
        onDismiss: @escaping () -> Void,
        @ViewBuilder panel: @escaping () -> Panel
    ) -> some View {
        modifier(DSSelectionInspector(hasSelection: hasSelection, onDismiss: onDismiss, panel: panel))
    }
}
