//
//  ViewModel.swift
//  inclino
//
//  This view model serves as a thin coordinator between motion input, inclinometer engine, and the UI.
//  Exposes structured state; should not format strings or own user-facing copy.
//

import Foundation

/// Coordinates motion updates with inclinometer logic and publishes `InclinometerState`
/// for the view to render.
///
/// The view controller owns the lifecycle: call `start()` in `viewWillAppear` and
/// `stop()` in `viewWillDisappear`. User gestures map to `advanceCalibration()` and
/// `resetCalibration()`.
final class ViewModel {

    /// Delivers the latest `state` after every change.
    ///
    /// Assign this once (typically in `viewDidLoad`) to push updates into the UI.
    /// The closure is invoked on the main queue because motion updates arrive there.
    var onStateChange: ((InclinometerState) -> Void)?

    /// Current inclinometer snapshot: calibrated angle, calibration phase, and any error.
    ///
    /// Read this after `start()` to render the initial UI before the first motion sample arrives.
    private(set) var state = InclinometerState.initial

    /// `true` while the motion provider is actively delivering pitch samples.
    var isRunning: Bool {
        motionProvider.isDeviceMotionActive
    }

    private let motionProvider: MotionProviding
    private let engine: InclinometerEngine
    private var currentError: InclinometerError?

    /// Creates a view model.
    ///
    /// - Parameters:
    ///   - motionProvider: Source of pitch samples (`CoreMotionProvider` in production,
    ///     `MockMotionProvider` in UI tests). Build via `AppComposition.makeMotionProvider()`.
    ///   - smoothingAlpha: Low-pass filter strength passed to `InclinometerEngine`.
    ///     Use `1.0` in tests for deterministic readings; production uses `InclinometerMath.smoothingAlpha`.
    init(motionProvider: MotionProviding, smoothingAlpha: Double = InclinometerMath.smoothingAlpha) {
        self.motionProvider = motionProvider
        self.engine = InclinometerEngine(smoothingAlpha: smoothingAlpha)
    }

    deinit {
        stop()
    }

    /// Begins receiving pitch samples and updating `state`.
    ///
    /// No-op if motion updates are already active. When hardware is unavailable,
    /// sets `state.error` to `.motionUnavailable` and does not start the provider.
    /// Clears any previous error on a successful start.
    func start() {
        guard !motionProvider.isDeviceMotionActive else { return }
        guard motionProvider.isDeviceMotionAvailable else {
            currentError = .motionUnavailable
            publish(displayAngle: nil)
            return
        }

        currentError = nil
        publish()

        motionProvider.start(interval: 1.0 / 30.0) { [weak self] pitch, sensorError in
            guard let self else { return }

            if let sensorError {
                self.currentError = .sensorError(sensorError.localizedDescription)
                self.publish(displayAngle: nil)
                return
            }

            guard let pitch else {
                self.publish(displayAngle: nil)
                return
            }

            let displayAngle = self.engine.ingest(pitchDegrees: pitch)
            self.publish(displayAngle: displayAngle)
        }
    }

    /// Stops motion updates and clears buffered samples.
    ///
    /// Sets `state.displayAngle` to `nil` until `start()` is called again.
    /// Safe to call multiple times.
    func stop() {
        motionProvider.stop()
        engine.clearSamples()
        publish(displayAngle: nil)
    }

    /// Records the next step of the two-point calibration flow.
    ///
    /// Call when the user taps the reading. The first call captures the current angle;
    /// the second call (after a 180° flip) computes the offset from both samples.
    ///
    /// Updates `state.calibrationPhase` to `.awaitingSecondSample` or `.completed`.
    /// No-op when `state.error` is set or no sample has been received yet.
    func advanceCalibration() {
        guard currentError == nil else { return }

        let phase = engine.advanceCalibration()

        // After step 1 the mock provider simulates the 180° flip for UI tests.
        if phase == .awaitingSecondSample {
            motionProvider.advanceSimulatedReading()
        }

        publish(displayAngle: engine.currentDisplayAngle)
    }

    /// Clears the calibration offset and returns to `.idle` phase.
    ///
    /// Does not stop motion updates. The next `state` update reflects the raw
    /// (uncalibrated) angle from the latest sample.
    func resetCalibration() {
        engine.resetCalibration()
        publish(displayAngle: engine.currentDisplayAngle)
    }

    // MARK: - State publishing

    private func publish(displayAngle: Double?? = nil) {
        let resolvedAngle: Double?
        switch displayAngle {
        case .none:
            resolvedAngle = engine.currentDisplayAngle
        case .some(let angle):
            resolvedAngle = angle
        }

        state = InclinometerState(
            displayAngle: resolvedAngle,
            calibrationPhase: engine.calibrationPhase,
            error: currentError
        )
        onStateChange?(state)
    }
}
