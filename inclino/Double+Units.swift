//
//  Double+Degrees.swift
//  inclino
//
//  Created by Oleh Naumenko on 05.07.2026.
//

// MARK: - Units

extension Double {
    /// CoreMotion attitude angles are in radians; the app works in degrees.
    var radiansToDegrees: Double {
        self * 180.0 / .pi
    }
}
