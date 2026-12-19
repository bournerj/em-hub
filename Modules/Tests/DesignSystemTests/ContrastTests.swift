import Foundation
import Testing

/// Checks the colour pairs the design system actually draws against the WCAG
/// 2 contrast minimums, in light and dark. It reads the colour assets as the
/// app ships them, so a change to a colour that breaks contrast fails here.
struct ContrastTests {
    /// Small text needs 4.5:1. Controls and meaningful graphics need 3:1.
    private nonisolated static let text = 4.5
    private nonisolated static let graphic = 3.0

    fileprivate struct Pair: CustomTestStringConvertible {
        let foreground: String
        let background: String
        let minimum: Double
        var testDescription: String { "\(foreground) on \(background)" }
    }

    fileprivate nonisolated static let pairs: [Pair] = {
        let surfaces = ["Surface", "Sidebar", "Subtle"]
        let words = ["Ink", "Slate", "Navy", "Green", "Amber", "Red"]
        return surfaces.flatMap { surface in words.map { Pair(foreground: $0, background: surface, minimum: text) } } + [
            // Badges draw their text on a tint.
            Pair(foreground: "Navy", background: "NavyTint", minimum: text),
            Pair(foreground: "Red", background: "RedTint", minimum: text),
            Pair(foreground: "Amber", background: "AmberTint", minimum: text),
            // The primary button.
            Pair(foreground: "OnAccent", background: "AccentFill", minimum: text),
            // The edge of a secondary button and of a field.
            Pair(foreground: "ControlBorder", background: "Surface", minimum: graphic),
        ]
    }()

    @Test(arguments: pairs, ["light", "dark"])
    fileprivate func meetsMinimum(pair: Pair, appearance: String) throws {
        let foreground = try Self.colour(pair.foreground, appearance)
        let background = try Self.colour(pair.background, appearance)
        let ratio = Self.contrast(foreground, background)
        #expect(
            ratio >= pair.minimum,
            "\(pair.testDescription) in \(appearance) is \(String(format: "%.2f", ratio)):1; needs \(pair.minimum):1"
        )
    }

    @Test func everyColourHasALightAndADarkValue() throws {
        for name in try Self.colourNames() {
            _ = try Self.colour(name, "light")
            _ = try Self.colour(name, "dark")
        }
    }

    @Test func theContrastMathMatchesKnownValues() {
        #expect(abs(Self.contrast((0, 0, 0), (1, 1, 1)) - 21) < 0.001)
        #expect(abs(Self.contrast((1, 1, 1), (1, 1, 1)) - 1) < 0.001)
        // #767676 on white is the classic 4.54:1 grey.
        #expect(abs(Self.contrast((0x76 / 255, 0x76 / 255, 0x76 / 255), (1, 1, 1)) - 4.54) < 0.01)
    }

    // MARK: Reading the assets

    private typealias RGB = (Double, Double, Double)

    private static let assets = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appending(path: "Sources/DesignSystem/Resources/Colors.xcassets")

    private static func colourNames() throws -> [String] {
        try FileManager.default.contentsOfDirectory(atPath: assets.path)
            .filter { $0.hasSuffix(".colorset") }.map { String($0.dropLast(".colorset".count)) }.sorted()
    }

    private struct Colorset: Decodable {
        struct Entry: Decodable {
            struct Appearance: Decodable { let value: String }
            struct Colour: Decodable { let components: [String: String] }
            let appearances: [Appearance]?
            let color: Colour
        }
        let colors: [Entry]
    }

    private static func colour(_ name: String, _ appearance: String) throws -> RGB {
        let data = try Data(contentsOf: assets.appending(path: "\(name).colorset/Contents.json"))
        let set = try JSONDecoder().decode(Colorset.self, from: data)
        let entry = try #require(set.colors.first { entry in
            appearance == "dark" ? entry.appearances?.contains { $0.value == "dark" } == true : entry.appearances == nil
        })
        func component(_ key: String) throws -> Double { try #require(entry.color.components[key].flatMap(Double.init)) }
        return (try component("red"), try component("green"), try component("blue"))
    }

    // MARK: WCAG 2 maths

    private static func luminance(_ c: RGB) -> Double {
        func linear(_ v: Double) -> Double { v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
        return 0.2126 * linear(c.0) + 0.7152 * linear(c.1) + 0.0722 * linear(c.2)
    }

    private static func contrast(_ a: RGB, _ b: RGB) -> Double {
        let (light, dark) = (max(luminance(a), luminance(b)), min(luminance(a), luminance(b)))
        return (light + 0.05) / (dark + 0.05)
    }
}
