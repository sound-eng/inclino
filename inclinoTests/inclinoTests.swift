//
//  inclinoTests.swift
//  inclinoTests
//

import XCTest
@testable import inclino

final class inclinoTests: XCTestCase {

    // MARK: - InclinometerMath

    /// Make sure smoothing filter simply uses first sample when no previous sample value is available (i.e. in the beginning).
    func testSmoothingWhenNoPreviousValue() {
        XCTAssertEqual(InclinometerMath.smooth(previous: nil, newValue: 10), 10)
    }

    /// A test that confirms we are using ETA smoothing that weights the recent values more than previous ones.
    func testSmoothingBlendsTowardNewValue() {
        let smoothed = InclinometerMath.smooth(previous: 0, newValue: 10, alpha: 0.2)
        XCTAssertEqual(smoothed, 2, accuracy: 0.0001)
    }

    func testCalibrationSubtractsOffset() {
        XCTAssertEqual(InclinometerMath.calibrated(rawDegrees: 12.5, offset: 2.5), 10)
    }

    func testTwoPointOffsetAveragesReadings() {
        XCTAssertEqual(InclinometerMath.twoPointOffset(first: 2.0, second: -2.0), 0)
    }

    func testTwoPointOffsetRecoversBias() {
        let offset = InclinometerMath.twoPointOffset(first: 1.5, second: -0.5)
        XCTAssertEqual(offset, 0.5, accuracy: 0.0001)
        XCTAssertEqual(InclinometerMath.calibrated(rawDegrees: 1.5, offset: offset), 1.0, accuracy: 0.0001)
        XCTAssertEqual(InclinometerMath.calibrated(rawDegrees: -0.5, offset: offset), -1.0, accuracy: 0.0001)
    }

    func testFormatIncludesDegreeSymbol() {
        XCTAssertEqual(InclinometerMath.format(degrees: 3.456), "3.5°")
    }

    // MARK: - InclinometerEngine

    func testEngineTwoPointCalibrationFlow() {
        let engine = InclinometerEngine(smoothingAlpha: 1.0)

        XCTAssertEqual(engine.ingest(pitchDegrees: 1.5), 1.5)
        XCTAssertEqual(engine.advanceCalibration(), .awaitingSecondSample)

        XCTAssertEqual(engine.ingest(pitchDegrees: -0.5), -0.5)
        XCTAssertEqual(engine.advanceCalibration(), .completed)
        XCTAssertEqual(engine.currentDisplayAngle ?? 0, -1.0, accuracy: 0.0001)

        engine.resetCalibration()
        XCTAssertEqual(engine.calibrationPhase, .idle)
        XCTAssertEqual(engine.currentDisplayAngle ?? 0, -0.5, accuracy: 0.0001)
    }

    // MARK: - InclinometerPresenter

    func testPresenterMapsCalibrationPhasesToMessages() {
        XCTAssertEqual(
            InclinometerPresenter.statusMessage(for: InclinometerState(displayAngle: 0, calibrationPhase: .idle, error: nil)),
            InclinometerPresenter.idleStatusMessage
        )
        XCTAssertEqual(
            InclinometerPresenter.statusMessage(for: InclinometerState(displayAngle: 0, calibrationPhase: .awaitingSecondSample, error: nil)),
            "Rotate 180°, tap to calibrate"
        )
        XCTAssertEqual(
            InclinometerPresenter.statusMessage(for: InclinometerState(displayAngle: 0, calibrationPhase: .completed, error: nil)),
            "Calibrated"
        )
    }

    // MARK: - ViewModel

    func testViewModelCalibrationFlowWithMockMotion() {
        let mock = MockMotionProvider(pitchSequence: [1.5, -0.5])
        let viewModel = ViewModel(motionProvider: mock, smoothingAlpha: 1.0)

        let readingReady = expectation(description: "reading ready")
        viewModel.onStateChange = { state in
            if InclinometerPresenter.angleText(for: state) == "1.5°" {
                readingReady.fulfill()
            }
        }

        viewModel.start()
        wait(for: [readingReady], timeout: 1)

        viewModel.advanceCalibration()
        XCTAssertEqual(viewModel.state.calibrationPhase, .awaitingSecondSample)
        XCTAssertEqual(InclinometerPresenter.angleText(for: viewModel.state), "-0.5°")

        viewModel.advanceCalibration()
        XCTAssertEqual(viewModel.state.calibrationPhase, .completed)
        XCTAssertEqual(InclinometerPresenter.angleText(for: viewModel.state), "-1.0°")

        viewModel.resetCalibration()
        XCTAssertEqual(viewModel.state.calibrationPhase, .idle)
        XCTAssertEqual(InclinometerPresenter.angleText(for: viewModel.state), "-0.5°")

        viewModel.stop()
    }

    func testViewModelMotionUnavailable() {
        let mock = MockMotionProvider(pitchSequence: [0], forcedUnavailable: true)
        let viewModel = ViewModel(motionProvider: mock)

        viewModel.start()
        XCTAssertEqual(viewModel.state.error, .motionUnavailable)
        XCTAssertEqual(
            InclinometerPresenter.statusMessage(for: viewModel.state),
            "Motion sensors unavailable"
        )
    }
}
