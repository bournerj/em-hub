import AppKit
import SnapshotTesting
import SwiftUI
import Testing

/// Takes a picture of a view in light and dark and compares it with the one
/// saved in `__Snapshots__`. Delete a picture and run again to record a new one.
@MainActor
func assertAppearances(
    of view: some View,
    width: CGFloat = 480,
    fileID: StaticString = #fileID,
    file: StaticString = #filePath,
    testName: String = #function,
    line: UInt = #line,
    column: UInt = #column
) {
    for (name, scheme) in [("light", ColorScheme.light), ("dark", ColorScheme.dark)] {
        let framed = view
            .padding(16)
            .frame(width: width, alignment: .leading)
            .background(Color(nsColor: scheme == .dark ? .black : .white))
            .environment(\.colorScheme, scheme)
        let window = NSWindow(
            contentRect: .zero, styleMask: [], backing: .buffered, defer: true
        )
        window.appearance = NSAppearance(named: scheme == .dark ? .darkAqua : .aqua)
        let host = NSHostingView(rootView: framed)
        window.contentView = host
        host.frame = NSRect(origin: .zero, size: host.fittingSize)
        host.layoutSubtreeIfNeeded()
        assertSnapshot(
            of: host, as: .image(precision: 0.99, perceptualPrecision: 0.98), named: name,
            fileID: fileID, file: file, testName: testName, line: line, column: column
        )
    }
}

/// How big a view wants to be at a given text size.
@MainActor
func fittingSize(of view: some View, dynamicTypeSize: DynamicTypeSize) -> CGSize {
    NSHostingView(rootView: view.environment(\.dynamicTypeSize, dynamicTypeSize)).fittingSize
}
