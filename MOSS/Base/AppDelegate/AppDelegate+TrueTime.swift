//
//  AppDelegate+TrueTime.swift
//  MOSS
//

import Foundation
import Kronos

extension AppDelegate {
    func configTrueTime() {
        // Start one sync, using time.apple.com by default
        Clock.sync(completion: { date, offset in
            // date is the current time calibrated by NTP
            // offset is the offset from system time (seconds)
            APPILog("AppDelegate Clock sync date: \(String(describing: date)), offset: \(String(describing: offset))")
        })
    }

    /// Prefers the NTP time from the Kronos SDK
    static var currentTimestamp: Int {
        if let now = Clock.now {
            return Int(now.timeIntervalSince1970)
        } else {
            return Date().currentTimestamp
        }
    }

    static var currentTimeMillis: Int {
        if let now = Clock.now {
            return Int(now.timeIntervalSince1970 * 1000)
        } else {
            return Date().currentTimeMillis
        }
    }
}
