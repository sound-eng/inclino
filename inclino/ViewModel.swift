//
//  ViewModel.swift
//  inclino
//
//  Created by oleg.naumenko on 15.09.2021.
//

import UIKit
import CoreMotion
import Combine

class ViewModel {
    
    var readingUpdate = {}
    var isRunning: Bool {
        return timer != nil
    }
    private(set) var currentReading: String
    
    private var timer: Timer?
    private let interval: TimeInterval = 0.1
    private let manager = CMMotionManager()
    private let readingFormat = "%2.1f°"
    private let defaultReading = "--.-°"
    
    init() {
        currentReading = defaultReading
        registerNotifications()
    }
    
    deinit {
        stop()
        NotificationCenter.default.removeObserver(self)
    }
    
    private func registerNotifications() {
        let nc = NotificationCenter.default
        nc.addObserver(self, selector: #selector(onDidBecomeActive(_:)), name: UIApplication.didBecomeActiveNotification, object: nil)
        nc.addObserver(self, selector: #selector(onWillResignActive(_:)), name: UIApplication.willResignActiveNotification, object: nil)
    }
    
    @objc private func onDidBecomeActive(_ n: Notification) {
        self.start()
    }
    
    @objc private func onWillResignActive(_ n: Notification) {
        self.stop()
    }
    
    func start() {
        print("Start")
        if !manager.isDeviceMotionAvailable {
            print("Device motion not available")
            return
        }
        manager.startDeviceMotionUpdates()
        startTimer()
    }
    
    func stop() {
        print("Stop")
        manager.stopDeviceMotionUpdates()
        stopTimer()
    }
    
    private func startTimer() {
        print("motion: \(String(describing: manager.deviceMotion)), \(manager.isDeviceMotionActive)")
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true, block: { [unowned self] tm in
            self.updateAngleReadings()
        })
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func updateAngleReadings() {
        guard let attitude = manager.deviceMotion?.attitude else {
            currentReading = defaultReading
            readingUpdate()
            NSLog("no attitude available")
            return
        }
        let output = String(format: readingFormat, attitude.pitch.degrees)
        if output != currentReading {
            currentReading = output
            readingUpdate()
            NSLog(attitude.logDescription)
        }
    }
}

extension CMAttitude {
    var logDescription: String {
        return String(format: "att p=%2.4f  r=%2.4f  y=%2.4f", pitch, roll, yaw)
    }
}

extension Double {
    var degrees: Double {
        return self * 180.0 / Double.pi
    }
}
