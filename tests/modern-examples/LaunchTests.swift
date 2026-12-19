import XCTest

final class LaunchTests: XCTestCase {
    func testFirstScreenAcceptsTapsAfterResume() {
        checkLaunch(redisplay: false)
    }

    func testStoryboardRedisplayAfterResume() {
        checkLaunch(redisplay: true)
    }

    private func resume(_ app: XCUIApplication, count: Int) {
        XCUIDevice.shared.press(.home)
        let backgrounded = NSPredicate { _, _ in
            app.state == .runningBackground || app.state == .runningBackgroundSuspended
        }
        let background = XCTNSPredicateExpectation(predicate: backgrounded, object: app)
        wait(for: [background], timeout: 20)
        app.activate()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 20), "App did not resume")
        // Foregrounding the process can precede React Native's active event.
        XCTAssertTrue(app.staticTexts["Resumed \(count)"].waitForExistence(timeout: 15),
                      "React Native did not acknowledge the foreground transition")
    }

    private func tap(_ button: XCUIElement) {
        let ready = XCTNSPredicateExpectation(predicate: NSPredicate(format: "hittable == true"), object: button)
        wait(for: [ready], timeout: 15)
        button.tap()
    }

    private func checkLaunch(redisplay: Bool) {
        continueAfterFailure = false
        let app = XCUIApplication()
        if redisplay { app.launchArguments.append("rnss-repeat") }
        app.launch()
        XCTAssertTrue(app.staticTexts["Welcome home"].waitForExistence(timeout: 45), "First screen missing")
        let first = app.buttons["Taps 0"]
        XCTAssertTrue(first.waitForExistence(timeout: 15), "No first tap target")
        tap(first)
        XCTAssertTrue(app.buttons["Taps 1"].waitForExistence(timeout: 15), "First tap was blocked")

        resume(app, count: 1)
        let second = app.buttons["Taps 1"]
        XCTAssertTrue(second.waitForExistence(timeout: 15), "Counter lost on resume")
        tap(second)
        XCTAssertTrue(app.buttons["Taps 2"].waitForExistence(timeout: 15), "Tap after resume was blocked")
        if redisplay {
            tap(app.buttons["Taps 2"])
            let overlay = app.staticTexts["Repeat overlay"]
            XCTAssertTrue(overlay.waitForExistence(timeout: 15), "JS show did not restore the storyboard")
            // The test app calls hide once when it becomes active again.
            resume(app, count: 2)
            let gone = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: overlay)
            wait(for: [gone], timeout: 15)
            tap(app.buttons["Taps 3"])
            XCTAssertTrue(app.buttons["Taps 4"].waitForExistence(timeout: 15), "Duplicate show blocked input")
        }
    }
}
