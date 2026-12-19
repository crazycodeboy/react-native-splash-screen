import XCTest

final class LaunchTests: XCTestCase {
    func testFirstScreenAcceptsTapsAfterResume() {
        checkLaunch(redisplay: false)
    }

    func testStoryboardRedisplayAfterResume() {
        checkLaunch(redisplay: true)
    }

    private func enterBackground(_ app: XCUIApplication, count: Int) -> Bool {
        // XCTest can miss the brief runningBackground state before suspension.
        // Retry only a Home action that left the app in the foreground.
        for attempt in 1...2 {
            XCUIDevice.shared.press(.home)
            if app.wait(for: .runningBackground, timeout: 10) { return true }
            let state = app.state
            if state == .runningBackgroundSuspended || state == .runningBackground { return true }
            guard state == .runningForeground && attempt == 1 else {
                XCTFail("Background transition \(count) failed on attempt \(attempt), state \(state.rawValue)")
                return false
            }
        }
        return false
    }

    private func resume(_ app: XCUIApplication, count: Int) {
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 20), "Not foreground before Home")
        guard enterBackground(app, count: count) else { return }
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
