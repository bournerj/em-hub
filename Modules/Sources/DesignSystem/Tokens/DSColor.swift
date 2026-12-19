import SwiftUI

/// Colours from the Paper file's `--color-*` tokens. Each has a light and a dark
/// value in `Resources/Colors.xcassets`, written by `scripts/generate-colors.py`.
/// Screens never use these directly; they use DesignSystem components.
enum DSColor {
    static let surface = Color("Surface", bundle: .module)
    static let sidebar = Color("Sidebar", bundle: .module)
    static let subtle = Color("Subtle", bundle: .module)
    static let line = Color("Line", bundle: .module)
    static let ink = Color("Ink", bundle: .module)
    static let slate = Color("Slate", bundle: .module)
    static let navy = Color("Navy", bundle: .module)
    static let navyTint = Color("NavyTint", bundle: .module)
    static let red = Color("Red", bundle: .module)
    static let redTint = Color("RedTint", bundle: .module)
    static let amber = Color("Amber", bundle: .module)
    static let amberTint = Color("AmberTint", bundle: .module)
    static let green = Color("Green", bundle: .module)
    static let onAccent = Color("OnAccent", bundle: .module)
    static let accentFill = Color("AccentFill", bundle: .module)
    static let controlBorder = Color("ControlBorder", bundle: .module)
}
