import AppKit
import EMCore
import SwiftUI

/// A real screen in a window that is never shown. Tests read it through its
/// accessibility tree, which is what VoiceOver reads, and press its controls the
/// way VoiceOver does. So a test here also shows that the screen can be used
/// without seeing it.
public final class HostedScreen {
    public struct NotFound: Error, CustomStringConvertible {
        public let description: String
        public init(description: String) { self.description = description }
    }

    /// One thing VoiceOver can land on.
    public struct Element {
        let object: NSObject
        public let role: String
        public let label: String
        public let value: String
        public let isSelected: Bool
        public let isEnabled: Bool
    }

    public let window: NSWindow
    private let closesWindow: Bool

    public init(_ view: some View, width: CGFloat = 1300, height: CGFloat = 2400) {
        // SwiftUI builds its accessibility tree only once something asks for it.
        let app = NSApplication.shared
        app.perform(NSSelectorFromString("accessibilitySetValue:forAttribute:"), with: true, with: "AXEnhancedUserInterface")
        closesWindow = true
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: width, height: height),
            styleMask: [.titled, .resizable], backing: .buffered, defer: false
        )
        window.isReleasedWhenClosed = false
        window.contentViewController = NSHostingController(rootView: view)
        window.setContentSize(NSSize(width: width, height: height))
        window.layoutIfNeeded()
    }

    /// The sheet over another screen. That screen closes it.
    private init(sheet: NSWindow) {
        window = sheet
        closesWindow = false
    }

    isolated deinit { if closesWindow { window.close() } }

    /// The sheet over this screen, once it has opened. A sheet only opens over a
    /// window that is on the screen, so this puts it there, but fully transparent.
    public func sheet() async throws -> HostedScreen {
        window.alphaValue = 0
        window.ignoresMouseEvents = true
        window.orderBack(nil)
        try await waitUntil("a sheet opens") { window.attachedSheet != nil }
        return HostedScreen(sheet: window.attachedSheet!)
    }

    public func waitUntilSheetCloses() async throws {
        try await waitUntil("the sheet closes") { window.attachedSheet == nil }
    }

    // MARK: Reading

    public var title: String { window.title }
    public var subtitle: String { window.subtitle }

    public var elements: [Element] {
        window.layoutIfNeeded()
        return window.contentView.map(elements(in:)) ?? []
    }

    private func elements(in root: NSObject) -> [Element] {
        var found: [Element] = []
        var seen: Set<ObjectIdentifier> = []
        func visit(_ object: NSObject) {
            guard seen.insert(ObjectIdentifier(object)).inserted else { return }
            found.append(Element(
                object: object,
                role: string(object, "accessibilityRole"), label: string(object, "accessibilityLabel"),
                value: spokenValue(object),
                isSelected: flag(object, "isAccessibilitySelected"), isEnabled: flag(object, "isAccessibilityEnabled")
            ))
            for child in children(object) { visit(child) }
        }
        visit(root)
        return found
    }

    /// Everything VoiceOver would say, one line per element.
    public var spoken: String {
        elements.map { [$0.label, $0.value].filter { !$0.isEmpty }.joined(separator: ": ") }
            .filter { !$0.isEmpty }.joined(separator: "\n")
    }

    /// What VoiceOver says for each cell of the table row that starts with `title`,
    /// leaving the title out. If several rows start that way, the first.
    public func row(_ title: String, columns: Int) throws -> [String] {
        let lines = spoken.components(separatedBy: "\n")
        guard let start = lines.firstIndex(of: title) else {
            throw NotFound(description: "No row \"\(title)\". The screen says:\n\(spoken)")
        }
        return Array(lines[(start + 1)...].prefix(columns - 1))
    }

    /// How VoiceOver says a status. A status in an ordinary tone is only its text.
    public static func status(_ text: String, _ tone: Tone) -> String {
        switch tone {
        case .neutral: text
        case .good: "Good, \(text)"
        case .warn: "Needs attention, \(text)"
        case .bad: "Urgent, \(text)"
        }
    }

    // MARK: Waiting

    /// Waits until the screen says all of `texts`.
    public func waitFor(_ texts: String...) async throws {
        try await wait(for: texts.joined(separator: "\" and \"")) { spoken in texts.allSatisfy(spoken.contains) }
    }

    public func waitUntilGone(_ text: String) async throws {
        try await wait(for: "no \(text)") { !$0.contains(text) }
    }

    /// Waits for something that isn't said on the screen, such as a value being saved.
    public func waitUntil(_ what: String, _ isDone: () async throws -> Bool) async throws {
        let deadline = ContinuousClock.now + .seconds(10)
        while ContinuousClock.now < deadline {
            if try await isDone() { return }
            try await Task.sleep(for: .milliseconds(10))
        }
        throw NotFound(description: "Waited until \(what). The screen says:\n\(spoken)")
    }

    private func wait(for what: String, until isDone: (String) -> Bool) async throws {
        let deadline = ContinuousClock.now + .seconds(10)
        while ContinuousClock.now < deadline {
            if isDone(spoken) { return }
            try await Task.sleep(for: .milliseconds(10))
        }
        throw NotFound(description: "Waited for \"\(what)\". The screen says:\n\(title) \(subtitle)\n\(spoken)")
    }

    // MARK: Using

    /// The control with this label, or failing that the first whose label contains
    /// it. Buttons come before plain text, which can say the same thing.
    public func control(_ label: String) throws -> Element {
        let all = elements
        let buttons = all.filter { ["AXButton", "AXRadioButton", "AXCheckBox", "AXLink"].contains($0.role) }
        for candidates in [buttons, all] {
            if let exact = candidates.first(where: { $0.label == label }) { return exact }
            if let close = candidates.first(where: { $0.label.contains(label) }) { return close }
        }
        throw NotFound(description: "No control \"\(label)\". The screen says:\n\(spoken)")
    }

    /// Presses a control once it is on the screen.
    public func press(_ label: String) async throws {
        try await waitFor(label)
        let button = try control(label)
        guard button.isEnabled else { throw NotFound(description: "\"\(label)\" is turned off") }
        if button.role == "AXRadioButton", choose(segment: button.label) { return }
        if !perform(button) {
            // AppKit's own parts, such as the segments of a picker, use the older message.
            let actions = read(button.object, "accessibilityActionNames") as? [String] ?? []
            guard actions.contains("AXPress") else {
                throw NotFound(description: "\"\(label)\" (\(button.role)) can't be pressed")
            }
            button.object.perform(NSSelectorFromString("accessibilityPerformAction:"), with: "AXPress")
        }
        await Task.yield()
    }

    private func perform(_ button: Element) -> Bool {
        let selector = NSSelectorFromString("accessibilityPerformPress")
        typealias Press = @convention(c) (NSObject, Selector) -> Bool
        return unsafeBitCast(button.object.method(for: selector), to: Press.self)(button.object, selector)
    }

    /// Presses a button in the window's toolbar, by its label.
    public func pressToolbar(_ label: String) async throws {
        func button() -> NSToolbarItem? { window.toolbar?.items.first { $0.label == label } }
        try await waitUntil("the toolbar has \(label)") { button() != nil }
        // The toolbar isn't part of the screen's own tree, so look inside the button's.
        guard let view = button()!.view, let control = elements(in: view).first(where: { $0.role == "AXButton" }), perform(control)
        else { throw NotFound(description: "Toolbar button \"\(label)\" can't be pressed") }
        await Task.yield()
    }

    /// Opens the menu with this label and chooses from it, then lets it close.
    public func choose(_ option: String, from label: String) async throws {
        let titles = try await openMenu(label, choosing: option)
        guard titles.contains(option) else { throw NotFound(description: "\"\(label)\" offers only \(titles)") }
    }

    /// Opens the menu with this label and closes it again without choosing.
    public func choices(from label: String) async throws -> [String] {
        try await openMenu(label, choosing: nil)
    }

    /// What the menu offers.
    private func openMenu(_ label: String, choosing option: String?) async throws -> [String] {
        try await waitFor(label)
        guard let popUp = elements.first(where: { $0.role == "AXPopUpButton" && $0.label == label }) else {
            throw NotFound(description: "No menu \"\(label)\". The screen says:\n\(spoken)")
        }
        var titles: [String] = []
        // An open menu waits for the mouse, so answer it as soon as it opens.
        let opened = NotificationCenter.default.addObserver(
            forName: NSMenu.didBeginTrackingNotification, object: nil, queue: nil
        ) { notification in
            nonisolated(unsafe) let menu = notification.object as? NSMenu
            MainActor.assumeIsolated {
                titles = menu?.items.map(\.title) ?? []
                if let option, let index = titles.firstIndex(of: option) { menu?.performActionForItem(at: index) }
                menu?.cancelTrackingWithoutAnimation()
            }
        }
        defer { NotificationCenter.default.removeObserver(opened) }
        _ = perform(popUp)
        try await waitUntil("the menu has opened") { !titles.isEmpty }
        return titles
    }

    /// Presses a key on its own, for a window's main button (Return) or cancel button (Esc).
    public func pressKey(_ characters: String, code: UInt16) {
        let event = NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: window.windowNumber, context: nil,
            characters: characters, charactersIgnoringModifiers: characters, isARepeat: false, keyCode: code
        )!
        _ = window.performKeyEquivalent(with: event)
    }

    /// Types into the screen's text field or note box, replacing what is there.
    /// - Parameter submit: Press Return at the end.
    public func type(_ text: String, submit: Bool = false) async throws {
        // A field ignores the keyboard while its last change is being saved.
        var editor: NSTextView?
        let deadline = ContinuousClock.now + .seconds(10)
        while editor == nil, ContinuousClock.now < deadline {
            window.layoutIfNeeded()
            let field = views(NSView.self).first {
                ($0 as? NSTextView)?.isEditable == true
                    || ($0 as? NSTextField).map { $0.isEditable && $0.isEnabled } == true
            }
            if let field, window.makeFirstResponder(field) {
                editor = (field as? NSTextView) ?? ((field as? NSTextField)?.currentEditor() as? NSTextView)
            }
            if editor == nil { try await Task.sleep(for: .milliseconds(10)) }
        }
        guard let editor else { throw NotFound(description: "Nowhere to type. The screen says:\n\(spoken)") }
        editor.selectAll(nil)
        editor.insertText(text, replacementRange: editor.selectedRange())
        await Task.yield()
        if submit { editor.doCommand(by: #selector(NSResponder.insertNewline(_:))) }
        await Task.yield()
    }

    /// Drags the detail panel shut, which is not the same as pressing its close button.
    public func dragPanelShut() async throws {
        let controllers = views(NSSplitView.self).compactMap { $0.delegate as? NSSplitViewController }
        guard let controller = controllers.first(where: { $0.splitViewItems.contains { $0.behavior == .inspector } }),
              let item = controller.splitViewItems.first(where: { $0.behavior == .inspector })
        else { throw NotFound(description: "No panel to drag") }
        let split = controller.splitView
        // While the panel is still sliding open the drag doesn't take, so keep at it.
        // Once it has shut it is left alone: staying shut is up to the screen.
        try await waitUntil("the panel is shut") {
            let width = item.viewController.view.frame.width
            try await Task.sleep(for: .milliseconds(300))
            guard !item.isCollapsed, width > 0, width == item.viewController.view.frame.width else { return item.isCollapsed }
            split.setPosition(split.bounds.width, ofDividerAt: split.arrangedSubviews.count - 2)
            return item.isCollapsed
        }
    }

    /// Pressing a segment makes AppKit run an event loop of its own. Ending that one
    /// can end the main one too, and Swift Testing then quits early and reports
    /// success with tests still unfinished. So set the segment the way a click would.
    private func choose(segment label: String) -> Bool {
        for control in views(NSSegmentedControl.self) {
            if let index = (0..<control.segmentCount).first(where: { control.label(forSegment: $0) == label }) {
                control.selectedSegment = index
                return control.sendAction(control.action, to: control.target)
            }
        }
        return false
    }

    /// The buttons of another window, such as a confirmation.
    public static func buttons(in window: NSWindow) -> [NSButton] {
        func all(_ view: NSView) -> [NSButton] { ((view as? NSButton).map { [$0] } ?? []) + view.subviews.flatMap(all) }
        return window.contentView.map(all) ?? []
    }

    /// The AppKit views of one kind, outermost first.
    public func views<Kind: NSView>(_: Kind.Type) -> [Kind] {
        func all(_ view: NSView) -> [Kind] { ((view as? Kind).map { [$0] } ?? []) + view.subviews.flatMap(all) }
        return window.contentView.map(all) ?? []
    }

    // MARK: Accessibility properties

    /// SwiftUI's nodes answer these messages without adopting the Swift protocol.
    private func read(_ object: NSObject, _ name: String) -> Any? {
        let selector = NSSelectorFromString(name)
        guard object.responds(to: selector) else { return nil }
        return object.perform(selector)?.takeUnretainedValue()
    }

    private func string(_ object: NSObject, _ name: String) -> String {
        switch read(object, name) {
        case let text as String: text
        case let text as NSAttributedString: text.string
        case let number as NSNumber: number.stringValue
        default: ""
        }
    }

    /// AppKit's list rows only answer the older message.
    private func children(_ object: NSObject) -> [NSObject] {
        let children = read(object, "accessibilityChildren") as? [NSObject] ?? []
        let selector = NSSelectorFromString("accessibilityAttributeValue:")
        guard children.isEmpty, object.responds(to: selector) else { return children }
        return object.perform(selector, with: "AXChildren")?.takeUnretainedValue() as? [NSObject] ?? []
    }

    /// An element with no value of its own, such as a chart, describes one instead.
    private func spokenValue(_ object: NSObject) -> String {
        let value = string(object, "accessibilityValue")
        return value.isEmpty ? string(object, "accessibilityValueDescription") : value
    }

    private func flag(_ object: NSObject, _ name: String) -> Bool {
        let selector = NSSelectorFromString(name)
        guard object.responds(to: selector) else { return false }
        typealias Read = @convention(c) (NSObject, Selector) -> Bool
        return unsafeBitCast(object.method(for: selector), to: Read.self)(object, selector)
    }
}

/// Fails the first time it is asked and never again, to test "Try again".
public nonisolated final class FailOnce: @unchecked Sendable {
    private let lock = NSLock()
    private var hasFailed = false

    public init() {}

    public func shouldFail() -> Bool {
        lock.withLock {
            defer { hasFailed = true }
            return !hasFailed
        }
    }
}
