//
//  inclinoUITests.swift
//  inclinoUITests
//

import XCTest

final class inclinoUITests: XCTestCase {

    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .landscapeLeft // app is landscape-only
        app = XCUIApplication()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    /// Finds a view by its accessibility identifier (works for interactive labels too).
    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any)[identifier]
    }

    /// Smoke test: app launches and shows the title plus both labels.
    func testLaunchShowsMainUI() throws {
        app.launch()

        XCTAssertTrue(app.staticTexts["inclino"].waitForExistence(timeout: 2))
        XCTAssertTrue(element("statusLabel").waitForExistence(timeout: 2))
        XCTAssertTrue(element("readingsLabel").waitForExistence(timeout: 2))
    }

    /// Verifies the error UI when motion hardware is forced unavailable.
    func testMotionUnavailableState() throws {
        app.launchArguments = ["-UITesting", "-ForceMotionUnavailable"]
        app.launch()

        let status = element("statusLabel")
        XCTAssertTrue(status.waitForExistence(timeout: 2))
        XCTAssertEqual(status.label, "Motion sensors unavailable")

        let reading = element("readingsLabel")
        XCTAssertEqual(reading.label, "--.-°")
    }

    /// Walks through two-tap calibration with mocked pitch values and checks each step.
    func testCalibrationFlow() throws {
        app.launchArguments = ["-UITesting", "-MockPitchSequence", "1.5,-0.5"]
        app.launch()

        let status = element("statusLabel")
        let reading = element("readingsLabel")

        XCTAssertTrue(status.waitForExistence(timeout: 2))
        XCTAssertEqual(status.label, "Lay phone flat, tap to calibrate")
        XCTAssertTrue(reading.waitForExistence(timeout: 2))
        XCTAssertEqual(reading.label, "1.5°")

        reading.tap()
        XCTAssertEqual(status.label, "Rotate 180°, tap to calibrate")
        XCTAssertEqual(reading.label, "-0.5°")

        reading.tap()
        XCTAssertEqual(status.label, "Calibrated")
        XCTAssertEqual(reading.label, "-1.0°")
    }

    /// Long-press on the reading clears calibration and restores the idle status.
    func testResetCalibration() throws {
        app.launchArguments = ["-UITesting", "-MockPitchSequence", "1.5,-0.5"]
        app.launch()

        let status = element("statusLabel")
        let reading = element("readingsLabel")

        XCTAssertTrue(reading.waitForExistence(timeout: 2))
        reading.tap()
        reading.tap()
        XCTAssertEqual(status.label, "Calibrated")

        reading.press(forDuration: 0.6)
        XCTAssertEqual(status.label, "Lay phone flat, tap to calibrate")
        XCTAssertEqual(reading.label, "-0.5°")
    }
}
