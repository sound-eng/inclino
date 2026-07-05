# inclino

A simple iOS inclinometer that measures surface tilt using the device motion sensors. Lay your iPhone on a surface to read the pitch angle in degrees, with optional two-point calibration to remove sensor bias.

## Requirements

- Xcode 15 or later
- iOS 15.6+ (iPhone or iPad)
- A physical device for real sensor readings (the Simulator has no motion hardware)

## Build

**In Xcode**

1. Clone the repository and open `inclino.xcodeproj`.
2. Select the **inclino** scheme and your iPhone as the run destination.
3. Press **Run** (⌘R).

**From the command line**

```bash
xcodebuild -project inclino.xcodeproj -scheme inclino -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Replace the simulator name with any available destination from `xcodebuild -showdestinations`.

## Use

1. Hold the phone in **landscape** (the app is landscape-only on iPhone).
2. Place it on the surface you want to measure. The large label shows the current angle (e.g. `3.5°`); the status line below guides calibration.
3. **Calibrate** (optional, recommended for accuracy):
   - Lay the phone flat on the surface and **tap** the angle reading.
   - **Rotate the phone 180°** on the same spot (flip it over) and **tap** again.
   - When calibration finishes, the status shows **Calibrated** and readings reflect the offset.
4. **Reset calibration**: **long-press** (about half a second) on the angle reading to clear the offset and start over.

If motion sensors are unavailable, the reading shows `--.-°` and the status explains the error.

## Tests

```bash
# Unit tests
xcodebuild test -project inclino.xcodeproj -scheme inclino -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:inclinoTests

# UI tests
xcodebuild test -project inclino.xcodeproj -scheme inclino -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:inclinoUITests
```

Or run **inclinoTests** / **inclinoUITests** from the Test navigator in Xcode (⌘U).

## Architecture

UIKit app with a small layered structure: `CoreMotionProvider` → `ViewModel` → `InclinometerEngine` → `InclinometerPresenter` → `ViewController`. Motion input is abstracted behind `MotionProviding` so unit and UI tests can run without hardware.
