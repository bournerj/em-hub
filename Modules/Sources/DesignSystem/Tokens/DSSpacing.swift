import CoreGraphics

/// The Paper file's `--space-*`, `--radius-*` and `--size-*` tokens.
public enum DSSpacing {
    public static let x2: CGFloat = 2
    public static let x4: CGFloat = 4
    public static let x8: CGFloat = 8
    public static let x12: CGFloat = 12
    public static let x16: CGFloat = 16
    public static let x20: CGFloat = 20
    public static let x24: CGFloat = 24
    public static let x28: CGFloat = 28
    public static let x32: CGFloat = 32
}

enum DSRadius {
    static let small: CGFloat = 4
    static let medium: CGFloat = 6
    static let large: CGFloat = 8
}

public enum DSSize {
    /// Width of the detail panel.
    public static let panelWidth: CGFloat = 360
    /// The detail panel can be dragged between these.
    public static let panelMinWidth: CGFloat = 280
    public static let panelMaxWidth: CGFloat = 480
    /// The narrowest the main content gets before the window stops shrinking.
    public static let contentMinWidth: CGFloat = 560
    /// Width of the sidebar.
    public static let sidebarWidth: CGFloat = 220
    /// The sidebar can be dragged between these.
    public static let sidebarMinWidth: CGFloat = 180
    public static let sidebarMaxWidth: CGFloat = 280
    /// Width of a sheet with a short form.
    static let formSheetWidth: CGFloat = 400
    static let control: CGFloat = 28
    static let hairline: CGFloat = 1
    static let rule: CGFloat = 2
    static let badgeColumn: CGFloat = 76
    static let ownerColumn: CGFloat = 84
    static let ageColumn: CGFloat = 32
    static let noteField: CGFloat = 72
    static let progress: CGFloat = 6
    static let lane: CGFloat = 56
    static let laneLabel: CGFloat = 96
    static let checkbox: CGFloat = 16
    static let areaColumn: CGFloat = 160
    static let dueColumn: CGFloat = 72
}
