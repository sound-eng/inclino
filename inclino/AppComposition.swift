//
//  AppComposition.swift
//  inclino
//
//  Composition root: the only place that wires concrete implementations.
//  View model and view controller stay free of ProcessInfo / launch-argument logic.
//

import Foundation

enum AppComposition {

    /// Builds the motion provider used in production, UI tests, and unit tests.
    static func makeMotionProvider() -> MotionProviding {
        guard UITestConfiguration.isUITesting else {
            return CoreMotionProvider()
        }

        return MockMotionProvider(
            pitchSequence: UITestConfiguration.mockPitchSequence,
            forcedUnavailable: UITestConfiguration.forceMotionUnavailable
        )
    }

    /// Smoothing is disabled in UI tests (alpha = 1) so readings are deterministic.
    static func makeSmoothingAlpha() -> Double {
        UITestConfiguration.isUITesting ? 1.0 : InclinometerMath.smoothingAlpha
    }

    /// View model factory
    static func makeViewModel() -> ViewModel {
        ViewModel(
            motionProvider: makeMotionProvider(),
            smoothingAlpha: makeSmoothingAlpha()
        )
    }
}
