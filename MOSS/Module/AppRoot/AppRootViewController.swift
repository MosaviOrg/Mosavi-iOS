//
//  AppRootViewController.swift
//  MOSS
//

import MossClientNet
import MossNostrKit
import UIKit

/// App root view controller; internally switches by login state
/// Start-up page: ``StartUpRootViewController``
/// Main tab page: ``MainTabBarViewController``
class AppRootViewController: UIViewController {

    var startUpRootVC: StartUpRootViewController?
    var mainTabBarVC: MainTabBarViewController?
    var gatewayEnvironment: GatewayEnvironment?
    var awakenTasksManager: AwakenTasksManager?
    var metadataDidUpsertObservers: [NSObjectProtocol] = []
    let metadataSyncQueue: OperationQueue = {
        let queue = OperationQueue()
        queue.name = "com.moss.extension.metadata-sync"
        queue.maxConcurrentOperationCount = 1
        queue.qualityOfService = .utility
        return queue
    }()

    // MARK: Life cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configDevice()
        configLoginUserData(new: AccountServiceInstance()?.keyPair)
        refreshChildController()
        addObserver()
    }

    // MARK: Observer
    private func addObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(accountDidChanged), name: .UserAccountDidChangedNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(accountBeforeSwitch), name: .UserAccountBeforeSwitchNotification, object: nil)
    }

    @objc func accountDidChanged(notification: Notification) {
        guard let userInfo = notification.userInfo else { return }
        let old = userInfo[UserDidChangedOldAccountKey] as? UserAccount
        let new = userInfo[UserDidChangedNewAccountKey] as? UserAccount
        configLoginUserData(old: old?.keyPair, new: new?.keyPair)
        // refresh UI
        if let old {
            APPILog("AppRootVC accountDidChanged old \(old.keyPair?.description ?? "nil")")
            // Exist old account
            if let new {
                APPILog("AppRootVC accountDidChanged new \(new.keyPair?.description ?? "nil")")
                // Exist new account, account switch
                // When switching accounts, destroy the old tabbar and create a new one
                removeMainTab()
                presentMainTab()
            } else {
                // Not exist new account, log out
                APPILog("AppRootVC accountDidChanged new nil")
                presentStartUp()
            }
        } else {
            // Not exist old account
            if let new {
                APPILog("AppRootVC accountDidChanged new \(new.keyPair?.description ?? "nil")")
                // Exist new account, login or register
                presentMainTab()
            }
        }
    }

    /// Before switching accounts, destroy instances tied to the old key
    @objc func accountBeforeSwitch(notification: Notification) {
        guard let userInfo = notification.userInfo else { return }
        let old = userInfo[UserDidChangedOldAccountKey] as? UserAccount
        configLoginUserData(old: old?.keyPair, new: nil)
    }

    /// Device-level configuration; called only once at app launch
    /// Added in 1.8.0
    /// - Parameter keyPair: Current user key pair, may be nil if not login
    func configDevice() {
        let keyPair = AccountServiceInstance()?.keyPair
        configDeviceService(keyPair: keyPair)
    }

    /// User-level configuration; called at app launch and on user switch, when AccountService has already been updated
    /// - Parameters:
    ///   - old: Last user, eg. log out
    ///   - new: New user, eg. log in
    /// - Note: Config Order is important
    func configLoginUserData(
        old: KeyPair? = nil,
        new: KeyPair? = nil
    ) {
        clearExtension(old: old)
        configDatabase(old: old, new: new)
        configFirebase(old: old, new: new)
        configExtension(new: new)
        configSocket(old: old, new: new)
        configService(old: old, new: new)
    }

    private func refreshChildController() {
        if AccountServiceInstance()?.isLogin == true {
            presentMainTab()
        } else {
            presentStartUp()
        }
    }

    private func presentStartUp() {
        if startUpRootVC != nil {
            return
        }
        startUpRootVC = StartUpRootViewController()
        if let startUpRootVC = startUpRootVC {
            self.mainTabBarVC?.willMove(toParent: nil)
            self.mainTabBarVC?.view.removeFromSuperview()
            self.mainTabBarVC?.removeFromParent()
            self.mainTabBarVC = nil
            addChild(startUpRootVC)
            view.addSubview(startUpRootVC.view)
            startUpRootVC.view.frame = view.bounds
            startUpRootVC.didMove(toParent: self)
        }
    }

    private func presentMainTab() {
        if mainTabBarVC != nil {
            return
        }
        mainTabBarVC = MainTabBarViewController.default()
        if let mainTabBarVC = mainTabBarVC {
            self.startUpRootVC?.willMove(toParent: nil)
            self.startUpRootVC?.view.removeFromSuperview()
            self.startUpRootVC?.removeFromParent()
            self.startUpRootVC = nil
            addChild(mainTabBarVC)
            view.addSubview(mainTabBarVC.view)
            mainTabBarVC.view.frame = view.bounds
            mainTabBarVC.didMove(toParent: self)
        }
    }
    private func removeMainTab() {
        mainTabBarVC?.willMove(toParent: nil)
        mainTabBarVC?.view.removeFromSuperview()
        mainTabBarVC?.removeFromParent()
        mainTabBarVC = nil
    }
}
