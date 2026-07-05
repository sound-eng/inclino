//
//  InclinometerPresenter.swift
//  inclino
//
//  Maps domain state to user-visible strings and presentation flags.
//  All copy lives here so it can be localized in one place later.
//

import Foundation

enum InclinometerPresenter {

    static let idleStatusMessage = "Lay phone flat, tap to calibrate"
    private static let awaitingSecondSampleMessage = "Rotate 180°, tap to calibrate"
    private static let calibratedMessage = "Calibrated"
    private static let motionUnavailableMessage = "Motion sensors unavailable"

    static func angleText(for state: InclinometerState) -> String {
        guard state.error == nil else {
            return InclinometerMath.defaultReading
        }
        guard let angle = state.displayAngle else {
            return InclinometerMath.defaultReading
        }
        return InclinometerMath.format(degrees: angle)
    }

    static func statusMessage(for state: InclinometerState) -> String {
        if let error = state.error {
            return message(for: error)
        }

        switch state.calibrationPhase {
        case .idle:
            return idleStatusMessage
        case .awaitingSecondSample:
            return awaitingSecondSampleMessage
        case .completed:
            return calibratedMessage
        }
    }

    static func showsErrorStyle(for state: InclinometerState) -> Bool {
        state.error != nil
    }

    private static func message(for error: InclinometerError) -> String {
        switch error {
        case .motionUnavailable:
            return motionUnavailableMessage
        case .sensorError(let message):
            return message
        }
    }
}
