//
//  AppDelegate.swift
//  MOSS
//

import UIKit
import MossClientCore
import ObjectiveC
import CYLTabBarController
import MMKV
import NXNavigationExtension
import SDWebImage
import MossKit
import MossClientNet
import MossClientUI
import SDWebImageWebPCoder

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    // CYLTabBarController still reads the main window from UIApplicationDelegate.window; the actual window is held by SceneDelegate.
    @objc weak var window: UIWindow?

    func application(_ application: UIApplication,
                     willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        MSLogger.configureForCurrentBuild()
        APPILog("--- App willFinishLaunchingWithOptions start ---")
        MMKV.initialize(rootDir: MMKV.mmkvBasePath())
        initializeEnv()
        configTrueTime()
        configureClientUI()
        configureNetworkEnvironment()
        configureDatabaseEnvironment()
        configureRelayEnvironment()
        configureFileUploadEnvironment()
        initFirebaseSDK()
        configSDWebImage()
        registerService()
        setupConfiguration()
        APPILog("--- App willFinishLaunchingWithOptions end ---")
        return true
    }

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        APPILog("--- App didFinishLaunchingWithOptions start ---")
        initCrowdinSDK()
        requestPushAuth(application: application)
        configVoIPPush()
        handleLaunchPush(launchOptions: launchOptions)
        logAppInfo()
        extensionService.appForeground = true
        APPILog("--- App didFinishLaunchingWithOptions end ---")
        return true
    }

    func sceneDidBecomeActive() {
        AppUserAgent.updateApplicationActiveState(true)
    }

    func sceneWillResignActive() {
        AppUserAgent.updateApplicationActiveState(false)
    }

    func sceneWillEnterForeground() {
        upsertTokens()
        extensionService.appForeground = true
        APPILog("--- App sceneWillEnterForeground ---")
    }

    func sceneDidEnterBackground() {
        extensionService.appForeground = false
        APPILog("--- App sceneDidEnterBackground ---")
    }

    func applicationDidReceiveMemoryWarning(_ application: UIApplication) {
        APPILog("App applicationDidReceiveMemoryWarning")
        SDImageCache.shared.clearMemory()
    }

    func application(
        _ application: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey: Any] = [:]
    ) -> Bool {
        handleOpenURL(url)
    }

    func handleOpenURL(_ url: URL) -> Bool {
        if canHandleShareExtension(url: url) {
            handleShareExtension(url: url)
            return true
        }
        if let qrCodeService = QRCodeServiceInstance(),
           qrCodeService.canHandleExternalQRCode(url: url) {
            qrCodeService.handleExternalQRCode(url: url)
            return true
        }
        return false
    }

    func application(
        _ application: UIApplication,
        continue userActivity: NSUserActivity,
        restorationHandler: @escaping ([any UIUserActivityRestoring]?) -> Void
    ) -> Bool {
        return true
    }

    // MARK: View configuration
    private func setupConfiguration() {
        let navigationClasses = [
            StartUpRootViewController.self,
            ChatRootNavigationController.self,
            ContactRootNavigationController.self,
            MineRootNavigationController.self,
            WebNavigationController.self,
            ChatBaseNavigationController.self,
            BaseNavigationController.self,
            DiscoverRootNavigationController.self
        ]
        MOSSNavigationBarHeightFixer.installIfNeeded(navigationControllerTypes: navigationClasses)
        MOSSTableViewTopEdgeEffect.installIfNeeded()

        let featureConfiguration = NXNavigationConfiguration.default
        featureConfiguration.navigationBarAppearance.tintColor = .brand7
        featureConfiguration.registerNavigationControllerClasses(navigationClasses) { navigationController, configuration in
            APPILog("UIKit(navigationController): \(navigationController.classForCoder)")
            navigationController.nx_prepareConfigureViewControllersCallback { viewController, _ in
                APPILog("UIKit(viewController): \(viewController.classForCoder)")
            }
            return configuration
        }
    }

    // MARK: App configuration

    private func configVoIPPush() {
#if ENABLE_CALLKIT
        APPILog("VoIP Applicaiton enable callkit")
        registerForVoIPPush()
#else
        APPILog("VoIP Applicaiton disable callkit")
#endif
    }

    private func configSDWebImage() {
        let imageCacheKeyFilter = SDWebImageCacheKeyFilter { url in
            if let urlQuery = url.query {
                return urlQuery
            }
            return url.absoluteString
        }
        // Add WebP support
        // iOS 14+ natively supports displaying WebP images
        // But SDWebImage needs an extra coder to encode/decode WebP images, especially to generate WebP data when uploading.
        let WebPCoder = SDImageWebPCoder.shared
        SDImageCodersManager.shared.addCoder(WebPCoder)

        SDWebImageManager.shared.cacheKeyFilter = imageCacheKeyFilter
        // Remote image requests get signature headers added through a single entry point; without an account the original request is kept.
        SDWebImageDownloader.shared.requestModifier = SDWebImageDownloaderRequestModifier { request in
            return RemoteResourceRequestSigner.signedRequest(request)
        }
    }

    private func registerService() {
        // Service register order is important
        ServiceCenter.shared.register(AccountService.self, for: AccountServiceProtocol.self)
        ServiceCenter.shared.register(SettingsService.self, for: SettingsServiceProtocol.self)
        // Init darkMode, language...before app launch
        SettingsServiceInstance.appRegisterService()
        ServiceCenter.shared.register(RelayManageService.self, for: RelayManageServiceProtocol.self)
        ServiceCenter.shared.register(QRCodeService.self, for: QRCodeServiceProtocol.self)
        ServiceCenter.shared.register(ContactService.self, for: ContactServiceProtocol.self)
        ServiceCenter.shared.register(ChatService.self, for: ChatServiceProtocol.self)
        ServiceCenter.shared.register(SearchService.self, for: SearchServiceProtocol.self)
        ServiceCenter.shared.register(NewCallService.self, for: ChatCallServiceProtocol.self)
        ServiceCenter.shared.register(ForwardService.self, for: ForwardServiceProtocol.self)
        ServiceCenter.shared.register(MomentsService.self, for: MomentsServiceProtocol.self)
    }
}

private enum MOSSTableViewTopEdgeEffect {
    private static var hasInstalled = false

    static func installIfNeeded() {
        guard #available(iOS 26.0, *), !hasInstalled else { return }
        hasInstalled = true

        let originalSelector = #selector(UITableView.didMoveToWindow)
        let swizzledSelector = #selector(UITableView.moss_didMoveToWindow)
        guard let originalMethod = class_getInstanceMethod(UITableView.self, originalSelector),
              let swizzledMethod = class_getInstanceMethod(UITableView.self, swizzledSelector) else {
            return
        }

        // topEdgeEffect does not support UIAppearance, so the top effect is turned off for table views when they enter the window.
        if class_addMethod(
            UITableView.self,
            originalSelector,
            method_getImplementation(swizzledMethod),
            method_getTypeEncoding(swizzledMethod)
        ) {
            class_replaceMethod(
                UITableView.self,
                swizzledSelector,
                method_getImplementation(originalMethod),
                method_getTypeEncoding(originalMethod)
            )
        } else {
            method_exchangeImplementations(originalMethod, swizzledMethod)
        }
    }
}

private extension UITableView {
    @objc func moss_didMoveToWindow() {
        moss_didMoveToWindow()
        if #available(iOS 26.0, *) {
            topEdgeEffect.isHidden = true
        }
    }
}
