# Changelog

## 2026-07-11

- Added app icon (placeholder; subject to change)

## 2026-07-05

- Pitch-based inclinometer using Core Motion
- Two-point calibration (tap reading → rotate 180° → tap again; long-press to reset)
- Smoothed angle display with status guidance
- Domain layer: math, engine, and calibration state machine
- `MotionProviding` abstraction with live and mock providers
- Unit and UI tests for calibration and motion-unavailable paths
- README with build, usage, and test instructions
- `.gitignore` for Xcode and local build artifacts
- Minimum deployment target set to iOS 15.6
- Landscape-focused UIKit UI and simplified app lifecycle
