//
//  InclinometerTypes.swift
//  inclino
//
//  Domain types shared across engine, view model, and presenter.
//  No UI strings or UIKit types belong here.
//

import Foundation

/// Errors surfaced when motion hardware or updates fail.
enum InclinometerError: Equatable {
    case motionUnavailable
    case sensorError(String)
}

/// Where the user is in the two-step calibration flow.
enum CalibrationPhase: Equatable {
    /// Ready to capture the first sample.
    case idle
    /// First sample stored; waiting for the 180° flip and second tap.
    case awaitingSecondSample
    /// Two-point calibration just finished; offset is applied.
    case completed
}

/// Snapshot of inclinometer state for the UI layer to render.
struct InclinometerState: Equatable {
    /// Calibrated angle in degrees, if a sensor sample is available.
    var displayAngle: Double?
    var calibrationPhase: CalibrationPhase
    var error: InclinometerError?

    static let initial = InclinometerState(
        displayAngle: nil,
        calibrationPhase: .idle,
        error: nil
    )
}
