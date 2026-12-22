// swift-tools-version: 6.2
//
// All modules live in this one local Swift package, laid out the way the Lists
// app is (after Real Clean Architecture in Android, translated to Swift):
//
//   Library modules   -> EMCore (shared plain values), DesignSystem
//   Component modules -> SessionComponent, TodayComponent  (domain + data, no UI framework)
//   UI modules        -> NavigationUI, TodayUI  (presentation: view models + SwiftUI views)
//   App module        -> the Xcode app target (composition root + navigation), see ../project.yml
//
// SwiftPM enforces the dependency rules for us: a target can only `import`
// what is listed in its `dependencies`. Component modules never see SwiftUI;
// UI modules depend on component modules but never on each other.

import PackageDescription

/// UI modules default to MainActor isolation, matching how SwiftUI views and
/// view models are used. Library and component modules stay nonisolated so
/// they can be used from any context, and from other platforms.
let uiSwiftSettings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "Modules",
    // The language the catalogs' source text is written in. SwiftPM requires
    // this for any target that has localised resources.
    defaultLocalization: "en",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "EMCore", targets: ["EMCore"]),
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "LocalStore", targets: ["LocalStore"]),
        .library(name: "SessionComponent", targets: ["SessionComponent"]),
        .library(name: "TodayComponent", targets: ["TodayComponent"]),
        .library(name: "EngineeringComponent", targets: ["EngineeringComponent"]),
        .library(name: "ServiceComponent", targets: ["ServiceComponent"]),
        .library(name: "ServiceUI", targets: ["ServiceUI"]),
        .library(name: "PeopleComponent", targets: ["PeopleComponent"]),
        .library(name: "PeopleUI", targets: ["PeopleUI"]),
        .library(name: "FinanceComponent", targets: ["FinanceComponent"]),
        .library(name: "FinanceUI", targets: ["FinanceUI"]),
        .library(name: "DeliveryComponent", targets: ["DeliveryComponent"]),
        .library(name: "DeliveryUI", targets: ["DeliveryUI"]),
        .library(name: "ActionsComponent", targets: ["ActionsComponent"]),
        .library(name: "ActionsUI", targets: ["ActionsUI"]),
        .library(name: "GoalsComponent", targets: ["GoalsComponent"]),
        .library(name: "GoalsUI", targets: ["GoalsUI"]),
        .library(name: "RisksComponent", targets: ["RisksComponent"]),
        .library(name: "RisksUI", targets: ["RisksUI"]),
        .library(name: "SecurityComponent", targets: ["SecurityComponent"]),
        .library(name: "SecurityUI", targets: ["SecurityUI"]),
        .library(name: "NavigationUI", targets: ["NavigationUI"]),
        .library(name: "EngineeringUI", targets: ["EngineeringUI"]),
        .library(name: "TodayUI", targets: ["TodayUI"]),
        // For the app's own unit tests. Never linked into the app.
        .library(name: "ScreenTesting", targets: ["ScreenTesting"]),
    ],
    dependencies: [
        // Only the DesignSystem tests use this. It is never linked into the app.
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.18.0"),
    ],
    targets: [
        // MARK: Library modules

        .target(name: "EMCore"),
        .testTarget(name: "EMCoreTests", dependencies: ["EMCore"]),

        // A small SQLite database on this Mac, with per-component migrations.
        // Holds the app's own records while it is being tried out.
        .target(name: "LocalStore"),
        .testTarget(name: "LocalStoreTests", dependencies: ["LocalStore"]),

        // Every colour, font, spacing value, icon and styled control comes from
        // here. scripts/check-design-system.sh fails CI if a UI module styles
        // anything itself.
        .target(
            name: "DesignSystem",
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(
            name: "DesignSystemTests",
            dependencies: [
                "DesignSystem",
                "ScreenTesting",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            swiftSettings: uiSwiftSettings
        ),

        // For tests only: draws a screen off-screen, reads it the way VoiceOver
        // does, and presses its controls.
        .target(name: "ScreenTesting", dependencies: ["EMCore"], path: "Tests/ScreenTesting", swiftSettings: uiSwiftSettings),

        // MARK: Component modules

        // Who is using the app.
        .target(name: "SessionComponent", dependencies: ["LocalStore"]),
        .testTarget(name: "SessionComponentTests", dependencies: ["SessionComponent", "LocalStore"]),

        // What needs the manager today: domain, use cases and the data behind them.
        .target(name: "TodayComponent", dependencies: ["EMCore", "LocalStore"]),
        .testTarget(name: "TodayComponentTests", dependencies: ["TodayComponent", "EMCore", "LocalStore"]),

        // Engineering performance, repositories, review queue and tooling.
        .target(name: "EngineeringComponent", dependencies: ["EMCore"]),
        .testTarget(name: "EngineeringComponentTests", dependencies: ["EngineeringComponent", "EMCore"]),

        // Support tickets, reliability figures, incidents and on call.
        .target(name: "ServiceComponent", dependencies: ["EMCore", "LocalStore"]),
        .testTarget(name: "ServiceComponentTests", dependencies: ["ServiceComponent", "EMCore", "LocalStore"]),

        // The team's people, growth plans, succession and hiring. Personal
        // information: only the engineering manager may load it.
        .target(name: "PeopleComponent", dependencies: ["EMCore"]),
        .testTarget(name: "PeopleComponentTests", dependencies: ["PeopleComponent", "EMCore"]),

        // Running costs, forecasts, licences and each service's cost and health.
        .target(name: "FinanceComponent", dependencies: ["EMCore", "LocalStore"]),
        .testTarget(name: "FinanceComponentTests", dependencies: ["FinanceComponent", "EMCore", "LocalStore"]),

        // Sprint progress, the board, roadmap milestones and dependencies.
        .target(name: "DeliveryComponent", dependencies: ["EMCore", "LocalStore"]),
        .testTarget(name: "DeliveryComponentTests", dependencies: ["DeliveryComponent", "EMCore", "LocalStore"]),

        // Vulnerabilities, expiring certificates and secrets, access reviews and audits.
        .target(name: "SecurityComponent", dependencies: ["EMCore"]),
        .testTarget(name: "SecurityComponentTests", dependencies: ["SecurityComponent", "EMCore"]),

        // The viewer's own list of things they owe people, and marking them done.
        .target(name: "ActionsComponent", dependencies: ["EMCore", "LocalStore"]),
        .testTarget(name: "ActionsComponentTests", dependencies: ["ActionsComponent", "EMCore", "LocalStore"]),

        // Quarterly objectives and key results, and how team objectives feed company ones.
        .target(name: "GoalsComponent", dependencies: ["EMCore", "LocalStore"]),
        .testTarget(name: "GoalsComponentTests", dependencies: ["GoalsComponent", "EMCore", "LocalStore"]),

        // The team's risk and decision log, and what the Head of Engineering may see of it.
        .target(name: "RisksComponent", dependencies: ["EMCore", "LocalStore"]),
        .testTarget(name: "RisksComponentTests", dependencies: ["RisksComponent", "EMCore", "LocalStore"]),

        // MARK: UI modules

        .target(
            name: "ServiceUI",
            dependencies: ["ServiceComponent", "EMCore", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(
            name: "ServiceUITests",
            dependencies: ["ServiceUI", "ServiceComponent", "EMCore", "ScreenTesting"],
            swiftSettings: uiSwiftSettings
        ),

        .target(
            name: "ActionsUI",
            dependencies: ["ActionsComponent", "EMCore", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(
            name: "ActionsUITests",
            dependencies: ["ActionsUI", "ActionsComponent", "EMCore", "ScreenTesting"],
            swiftSettings: uiSwiftSettings
        ),

        .target(
            name: "GoalsUI",
            dependencies: ["GoalsComponent", "EMCore", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(
            name: "GoalsUITests",
            dependencies: ["GoalsUI", "GoalsComponent", "EMCore", "ScreenTesting"],
            swiftSettings: uiSwiftSettings
        ),

        .target(
            name: "RisksUI",
            dependencies: ["RisksComponent", "EMCore", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(
            name: "RisksUITests",
            dependencies: ["RisksUI", "RisksComponent", "EMCore", "ScreenTesting"],
            swiftSettings: uiSwiftSettings
        ),

        .target(
            name: "PeopleUI",
            dependencies: ["PeopleComponent", "EMCore", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(
            name: "PeopleUITests",
            dependencies: ["PeopleUI", "PeopleComponent", "EMCore", "ScreenTesting"],
            swiftSettings: uiSwiftSettings
        ),

        .target(
            name: "FinanceUI",
            dependencies: ["FinanceComponent", "EMCore", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(
            name: "FinanceUITests",
            dependencies: ["LocalStore", "FinanceUI", "FinanceComponent", "EMCore", "ScreenTesting"],
            swiftSettings: uiSwiftSettings
        ),

        .target(
            name: "DeliveryUI",
            dependencies: ["DeliveryComponent", "EMCore", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(
            name: "DeliveryUITests",
            dependencies: ["LocalStore", "DeliveryUI", "DeliveryComponent", "EMCore", "ScreenTesting"],
            swiftSettings: uiSwiftSettings
        ),

        .target(
            name: "SecurityUI",
            dependencies: ["SecurityComponent", "EMCore", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(
            name: "SecurityUITests",
            dependencies: ["SecurityUI", "SecurityComponent", "EMCore", "ScreenTesting"],
            swiftSettings: uiSwiftSettings
        ),

        .target(
            name: "EngineeringUI",
            dependencies: ["EngineeringComponent", "EMCore", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(
            name: "EngineeringUITests",
            dependencies: ["EngineeringUI", "EngineeringComponent", "EMCore", "ScreenTesting"],
            swiftSettings: uiSwiftSettings
        ),

        .target(
            name: "NavigationUI",
            dependencies: ["EMCore", "SessionComponent", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(
            name: "NavigationUITests",
            dependencies: ["NavigationUI", "SessionComponent", "LocalStore", "EMCore", "ScreenTesting"],
            swiftSettings: uiSwiftSettings
        ),

        .target(
            name: "TodayUI",
            dependencies: ["TodayComponent", "EMCore", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(
            name: "TodayUITests",
            dependencies: ["TodayUI", "TodayComponent", "LocalStore", "ScreenTesting"],
            swiftSettings: uiSwiftSettings
        ),
    ]
)
