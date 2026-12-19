import SwiftUI

#if os(macOS)
import AppKit

/// Stops the window's sidebar from being dragged shut. The divider still moves
/// between the sidebar's minimum and maximum width, but stops at the minimum
/// instead of collapsing the sidebar.
struct DSSidebarPinning: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView { PinningView() }
    func updateNSView(_ view: NSView, context: Context) {}

    private final class PinningView: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            // The window's split view is built after this view is added to it.
            DispatchQueue.main.async { [weak self] in
                guard let controller = self?.window?.contentViewController else { return }
                Self.pinSidebars(in: controller)
            }
        }

        private static func pinSidebars(in controller: NSViewController) {
            if let split = controller as? NSSplitViewController {
                for item in split.splitViewItems where item.behavior == .sidebar {
                    item.canCollapse = false
                }
            }
            for child in controller.children { pinSidebars(in: child) }
        }
    }
}
#endif

extension View {
    /// The user can't drag the sidebar closed (macOS).
    func dsPinnedSidebar() -> some View {
        #if os(macOS)
        background(DSSidebarPinning())
        #else
        self
        #endif
    }
}
