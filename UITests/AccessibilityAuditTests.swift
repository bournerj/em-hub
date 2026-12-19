import XCTest

/// Opens every screen of the real app and runs Apple's accessibility audit on
/// it: contrast, labels, hit areas, clipped text and text that does not scale.
/// The app starts on an in-memory database, so every run begins the same way.
@MainActor
final class AccessibilityAuditTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = true
        app = XCUIApplication()
        app.launchEnvironment["EMHUB_DATABASE"] = "memory"
        app.launch()
    }

    func testSignInScreen() throws {
        XCTAssertTrue(app.staticTexts["Sign in"].waitForExistence(timeout: 10) || app.buttons["Sam Okafor"].waitForExistence(timeout: 10))
        try app.performAccessibilityAudit()
    }

    func testEveryAreaAsAnEngineeringManager() throws {
        try signIn(as: "Sam Okafor")
        try auditAllAreas()
    }

    func testEveryAreaAsTheHeadOfEngineering() throws {
        try signIn(as: "Morgan Ellis")
        try auditAllAreas()
    }

    // MARK: Helpers

    private let areas = [
        "Today", "My actions", "Engineering", "Delivery", "Service", "Security", "Finance", "People",
        "Goals", "Risks and decisions",
    ]

    private func signIn(as name: String) throws {
        let account = app.buttons[name]
        XCTAssertTrue(account.waitForExistence(timeout: 10), "No account called \(name)")
        account.click()
        XCTAssertTrue(app.staticTexts["Today"].waitForExistence(timeout: 10), "Signing in did not reach Today")
    }

    private func auditAllAreas() throws {
        for area in areas {
            let item = app.staticTexts[area].firstMatch
            XCTAssertTrue(item.waitForExistence(timeout: 5), "No sidebar item called \(area)")
            item.click()
            // Let the screen finish loading its figures.
            _ = app.progressIndicators.firstMatch.waitForNonExistence(timeout: 10)
            try XCTContext.runActivity(named: "Audit \(area)") { _ in
                try app.performAccessibilityAudit()
            }
        }
    }
}
