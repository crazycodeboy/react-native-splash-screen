import XCTest

final class LaunchTests: XCTestCase {
    func testFirstScreenAcceptsTapsAfterResume() {
        checkLaunch(redisplay: false)
    }

    func testStoryboardRedisplayAfterResume() {
        checkLaunch(redisplay: true)
    }

    private func checkLaunch(redisplay: Bool) {
        continueAfterFailure = false
        let app = XCUIApplication()
        if redisplay { app.launchArguments.append("rnss-repeat") }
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
        if redisplay {
            app.buttons["Taps 2"].tap()
            let overlay = app.staticTexts["Repeat overlay"]
            XCTAssertTrue(overlay.waitForExistence(timeout: 5))
            let gone = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: overlay)
            wait(for: [gone], timeout: 10)
            app.buttons["Taps 3"].tap()
            XCTAssertTrue(app.buttons["Taps 4"].waitForExistence(timeout: 10))
        }
    }
}
