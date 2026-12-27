import XCTest

@MainActor
final class LaunchTests: XCTestCase {
    private let app = XCUIApplication()

    private func shot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }

    func testTypesAndOpens() {
        app.launch()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5), "keyboard up without a tap")
        sleep(1)
        shot("1-start")
        app.typeText("12*(3+4)/5")
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label IN {'16.8', '16,8'}")).firstMatch.waitForExistence(timeout: 2))
        shot("2-sum")
        app.buttons["Apps"].tap()
        XCTAssertTrue(app.navigationBars["Apps"].waitForExistence(timeout: 3))
        shot("3-apps")
        app.buttons["Done"].tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 3), "keyboard back after the sheet")
        app.terminate()
        app.launch()
        app.typeText("remin")
        sleep(1)
        shot("4-typed")
        app.typeText("\n")
        let reminders = XCUIApplication(bundleIdentifier: "com.apple.reminders")
        let opened = reminders.wait(for: .runningForeground, timeout: 8)
        shot("5-opened")
        XCTAssertTrue(opened)
        app.activate()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5), "keyboard up on return")
        XCTAssertNotEqual(app.textFields["query"].value as? String, "remin")
        shot("6-back")
    }

    func testLandscape() {
        app.launch()
        XCUIDevice.shared.orientation = .landscapeLeft
        defer { XCUIDevice.shared.orientation = .portrait }
        app.typeText("remin")
        let row = app.buttons["Reminders"]
        XCTAssertTrue(row.waitForExistence(timeout: 3))
        sleep(1)
        shot("7-landscape")
        XCTAssertGreaterThan(app.frame.width, app.frame.height)
        XCTAssertTrue(row.isHittable)
    }
}
