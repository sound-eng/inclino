//
//  InclinometerEngine.swift
//  inclino
//
//  Pure inclinometer logic: smoothing, two-point calibration, and offset.
//  Knows nothing about CoreMotion, UIKit, or user-facing text.
//

import Foundation

/// Owns signal processing and the calibration state machine.
final class InclinometerEngine {

    private(set) var calibrationPhase: CalibrationPhase = .idle

    private var calibrationOffset: Double = 0
    private var smoothedAngle: Double?
    private var firstCalibrationSample: Double?
    private let smoothingAlpha: Double

    init(smoothingAlpha: Double = InclinometerMath.smoothingAlpha) {
        self.smoothingAlpha = smoothingAlpha
    }

    /// Incorporates a new pitch sample and returns the calibrated display angle.
    @discardableResult
    func ingest(pitchDegrees: Double) -> Double {
        let smoothed = InclinometerMath.smooth(
            previous: smoothedAngle,
            newValue: pitchDegrees,
            alpha: smoothingAlpha
        )
        smoothedAngle = smoothed
        return InclinometerMath.calibrated(rawDegrees: smoothed, offset: calibrationOffset)
    }

    /// Records the next calibration sample. Returns the new calibration phase.
    @discardableResult
    func advanceCalibration() -> CalibrationPhase {
        guard let angle = smoothedAngle else {
            return calibrationPhase
        }

        switch calibrationPhase {
        case .idle, .completed:
            firstCalibrationSample = angle
            calibrationPhase = .awaitingSecondSample
        case .awaitingSecondSample:
            if let first = firstCalibrationSample {
                calibrationOffset = InclinometerMath.twoPointOffset(first: first, second: angle)
            }
            firstCalibrationSample = nil
            calibrationPhase = .completed
        }

        return calibrationPhase
    }

    func resetCalibration() {
        calibrationOffset = 0
        firstCalibrationSample = nil
        calibrationPhase = .idle
    }

    /// Clears smoothed samples when motion updates stop.
    func clearSamples() {
        smoothedAngle = nil
    }

    /// Current calibrated angle derived from the latest smoothed sample.
    var currentDisplayAngle: Double? {
        guard let smoothedAngle else { return nil }
        return InclinometerMath.calibrated(rawDegrees: smoothedAngle, offset: calibrationOffset)
    }
}
