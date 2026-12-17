//
//  AppDelegate+Env.swift
//  MOSS
//

import Foundation
import MossClientNet

extension AppDelegate {
    func initializeEnv() {
        NetworkEnvironment.setDelegate(self)
    }
}
