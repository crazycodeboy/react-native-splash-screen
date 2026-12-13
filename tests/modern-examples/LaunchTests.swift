import XCTest

final class LaunchTests: XCTestCase {
    func testFirstScreenAcceptsTapsAfterResume() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.staticTexts["Welcome home"].waitForExistence(timeout: 30))
        let first = app.buttons["Taps 0"]
        XCTAssertTrue(first.waitForExistence(timeout: 10))
        first.tap()
        XCTAssertTrue(app.buttons["Taps 1"].waitForExistence(timeout: 10))

        XCUIDevice.shared.press(.home)
        XCTAssertTrue(app.wait(for: .runningBackground, timeout: 5) || app.state == .runningBackgroundSuspended)
        app.activate()
        let second = app.buttons["Taps 1"]
        XCTAssertTrue(second.waitForExistence(timeout: 10))
        second.tap()
        XCTAssertTrue(app.buttons["Taps 2"].waitForExistence(timeout: 10))
    }
}
