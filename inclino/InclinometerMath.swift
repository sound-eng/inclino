//
//  InclinometerMath.swift
//  inclino
//
//  Functions for signal processing and formatting.
//

import Foundation

/// Helpers for smoothing sensor data, applying calibration, and formatting angles.
enum InclinometerMath {

    /// Placeholder shown when no valid angle is available.
    static let defaultReading = "--.-°"

    /// Default low-pass filter weight for new samples (0–1).
    ///
    /// Lower values produce smoother but slower-responding readings.
    /// UI tests use `1.0` (no smoothing) for deterministic output.
    static let smoothingAlpha = 0.15

    /// Applies an exponential moving average to reduce sensor jitter.
    ///
    /// On the first sample (`previous` is `nil`), returns `newValue` unchanged.
    ///
    /// - Parameters:
    ///   - previous: Last smoothed value, or `nil` before the first sample.
    ///   - newValue: Latest raw reading in degrees.
    ///   - alpha: Blend factor for `newValue`; `(1 - alpha)` is applied to `previous`.
    /// - Returns: Smoothed angle in degrees.
    static func smooth(previous: Double?, newValue: Double, alpha: Double = smoothingAlpha) -> Double {
        guard let previous else { return newValue }
        return alpha * newValue + (1 - alpha) * previous
    }

    /// Subtracts a calibration offset from a raw angle.
    ///
    /// - Parameters:
    ///   - rawDegrees: Smoothed sensor reading in degrees.
    ///   - offset: Bias to remove, typically from two-point calibration.
    /// - Returns: Calibrated angle in degrees.
    static func calibrated(rawDegrees: Double, offset: Double) -> Double {
        rawDegrees - offset
    }

    /// Computes the calibration offset from two readings taken 180° apart.
    ///
    /// On the same surface, true tilt reverses sign while sensor bias does not.
    /// Averaging both readings cancels tilt and yields the bias to subtract.
    ///
    /// - Parameters:
    ///   - first: Reading with the phone in the initial orientation (degrees).
    ///   - second: Reading after a 180° flip on the same surface (degrees).
    /// - Returns: Offset in degrees to pass to `calibrated(rawDegrees:offset:)`.
    static func twoPointOffset(first: Double, second: Double) -> Double {
        (first + second) / 2
    }

    /// Formats an angle for display with one decimal place and a degree symbol.
    ///
    /// - Parameter degrees: Calibrated angle in degrees.
    /// - Returns: Display string, e.g. `"3.5°"` or `"-1.0°"`.
    static func format(degrees: Double) -> String {
        String(format: "%2.1f°", degrees)
    }
}
