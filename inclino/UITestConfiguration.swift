//
//  UITestConfiguration.swift
//  inclino
//
//  Reads launch arguments set by UI tests. Only AppComposition should consult this.
//

import Foundation

enum UITestConfiguration {

    static var isUITesting: Bool {
        ProcessInfo.processInfo.arguments.contains("-UITesting")
    }

    static var forceMotionUnavailable: Bool {
        ProcessInfo.processInfo.arguments.contains("-ForceMotionUnavailable")
    }

    static var mockPitchSequence: [Double] {
        guard let index = ProcessInfo.processInfo.arguments.firstIndex(of: "-MockPitchSequence"),
              ProcessInfo.processInfo.arguments.indices.contains(index + 1) else {
            return [0]
        }
        return ProcessInfo.processInfo.arguments[index + 1]
            .split(separator: ",")
            .compactMap { Double($0) }
    }
}
