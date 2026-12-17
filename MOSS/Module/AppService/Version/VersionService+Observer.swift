//
//  VersionService+AppStatusListener.swift
//  MOSS
//

import MossClientCore

extension VersionService {
    func addObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(accountDidRemove(_:)), name: .UserAccountDidRemove, object: nil)
    }

    @objc func accountDidRemove(_ notification: Notification) {
        guard let pubkey = notification.object as? String else {
            return
        }
        clearLastVersion(for: pubkey)
    }
}

extension VersionService: AppStatusListenerDelegate {
    // Check for version updates on every launch
    func appDidBecomeActive() {
        checkVersionUpgrade()
    }
    func appWillResignActive() {
        // do nothing
    }
    func appDidEnterBackground() {
        // do nothing
    }
}
