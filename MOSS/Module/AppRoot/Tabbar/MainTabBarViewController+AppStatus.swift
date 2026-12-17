//
//  MainTabBarViewController+AppStatus.swift
//  MOSS
//

import MossClientCore

extension MainTabBarViewController: AppStatusListenerDelegate {
    func addAppStatusObserver() {
        appStatusListener.addDelegate(self)
    }

    func removeAppStatusObserver() {
        appStatusListener.removeDelegate(self)
    }

    func appWillResignActive() {
        // Sync app badge count
        updateAppBadgeCount()
//        extensionService.appBadgeCount = chatUnreadCount
        APPILog("MainTabBar appWillResignActive: \(chatUnreadCount)")
    }

    func appDidBecomeActive() {
        APPILog("MainTabBar appDidBecomeActive")
        // The system may rebuild Tab buttons on foreground recovery; defer and reapply the CYL badge style.
        updateTabsBadgesDelay()
    }
}
