//
//  MotionProviding.swift
//  inclino
//
//  Abstraction over CoreMotion so domain logic stays testable without hardware.
//

import CoreMotion
import Foundation

/// Source of pitch samples in degrees. Hides CoreMotion from the view model.
protocol MotionProviding: AnyObject {
    /// Whether this device can provide motion updates.
    var isDeviceMotionAvailable: Bool { get }
    /// Whether `start` has been called and updates are active.
    var isDeviceMotionActive: Bool { get }

    /// Delivers pitch in degrees on the main queue at the given interval.
    /// Pass `nil` pitch when data is temporarily unavailable; pass `error` on failure.
    func start(interval: TimeInterval, handler: @escaping (Double?, Error?) -> Void)
    func stop()

    /// UI-test mocks advance to the next scripted pitch after calibration step 1.
    /// Production providers ignore this via the default implementation below.
    func advanceSimulatedReading()
}

extension MotionProviding {
    func advanceSimulatedReading() {}
}

// MARK: - Production

/// Live sensor readings via `CMMotionManager` (pitch, reference frame Z-vertical).
final class CoreMotionProvider: MotionProviding {

    private let manager = CMMotionManager()

    var isDeviceMotionAvailable: Bool {
        manager.isDeviceMotionAvailable
    }

    var isDeviceMotionActive: Bool {
        manager.isDeviceMotionActive
    }

    func start(interval: TimeInterval, handler: @escaping (Double?, Error?) -> Void) {
        manager.deviceMotionUpdateInterval = interval
        manager.startDeviceMotionUpdates(using: .xArbitraryZVertical, to: .main) { motion, error in
            if let error {
                handler(nil, error)
                return
            }
            handler(motion?.attitude.pitch.radiansToDegrees, nil)
        }
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
    }
}

// MARK: - UI tests

/// Scripted pitch values for UI tests; no hardware required.
final class MockMotionProvider: MotionProviding {

    private let pitchSequence: [Double]
    private var sequenceIndex = 0
    private var timer: Timer?
    private var handler: ((Double?, Error?) -> Void)?
    private let forcedUnavailable: Bool

    /// - Parameters:
    ///   - pitchSequence: Angles in degrees to emit; advances on `advanceSimulatedReading()`.
    ///   - forcedUnavailable: When `true`, simulates missing motion hardware.
    init(pitchSequence: [Double], forcedUnavailable: Bool = false) {
        self.pitchSequence = pitchSequence.isEmpty ? [0] : pitchSequence
        self.forcedUnavailable = forcedUnavailable
    }

    var isDeviceMotionAvailable: Bool {
        !forcedUnavailable
    }

    var isDeviceMotionActive: Bool {
        timer != nil
    }

    func start(interval: TimeInterval, handler: @escaping (Double?, Error?) -> Void) {
        self.handler = handler
        emitCurrentPitch()
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            self?.emitCurrentPitch()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        handler = nil
    }

    /// Moves to the next value in `pitchSequence` (simulates a 180° flip during calibration).
    func advanceSimulatedReading() {
        guard sequenceIndex < pitchSequence.count - 1 else { return }
        sequenceIndex += 1
        emitCurrentPitch()
    }

    private func emitCurrentPitch() {
        handler?(pitchSequence[sequenceIndex], nil)
    }
}
