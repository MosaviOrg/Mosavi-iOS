//
//  MainTabBarViewController.swift
//  MOSS
//

import CYLTabBarController
import MossKit
import FirebaseMessaging

/// App main tabBar vc after user login
class MainTabBarViewController: CYLTabBarController, CYLFlatDesignUITabBarControllerDelegate {

    deinit {
        removeAppStatusObserver()
        NotificationCenter.default.removeObserver(self)
    }

    class func `default`() -> MainTabBarViewController {
        let mainTabBarVc = MainTabBarViewController(
            viewControllers: rootViewControllers(),
            tabBarItemsAttributes: tabBarItemsAttributesForController()
        )
        var textAttr = [NSAttributedString.Key: Any]()
        textAttr[.font] = UIFont.pingFangRegular(ofSize: .bodyExtraSmall)

        let tabBarItem = UITabBarItem.appearance()
        tabBarItem.setTitleTextAttributes(textAttr, for: .normal)
        tabBarItem.setTitleTextAttributes(textAttr, for: .selected)
        // Must delay, because will not effect if set badge count directly
        mainTabBarVc.updateTabsBadgesDelay()

        return mainTabBarVc
    }

    // MARK: Lift Circle

    override func viewDidLoad() {
        super.viewDidLoad()

        delegate = self
        addObserver()
        updateTabBar()
    }

    override func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        if viewController != chatRootViewController {
            // Dismiss menu view when switch to other tab
            chatRootViewController?.dismissMenuView()
        }
        return super.tabBarController(tabBarController, shouldSelect: viewController)
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if previousTraitCollection?.userInterfaceStyle != traitCollection.userInterfaceStyle {
            updateUI()
            updateTabsBadgesDelay()
        }
    }

    // MARK: UI

    var chatRootViewController: ChatRootViewController? {
        guard let chatNav = viewControllers?.first as? ChatRootNavigationController,
              let chatVC = chatNav.viewControllers.first as? ChatRootViewController else {
            return nil
        }
        return chatVC
    }

    func updateTabBar() {
        if #available(iOS 26.0, *) {
            UITabBar.appearance().backgroundColor = .clear
        } else {
            UITabBar.appearance().backgroundColor = .bgColorSecondarycontainer
        }
        UITabBar.appearance().unselectedItemTintColor = .textColorPrimary
    }

    func updateUI() {
        updateTabBar()
        for (i, vc) in (viewControllers ?? []).enumerated() {
            let tabBarItem = Self.tabBarItemsAttributesForController()[i]
            if let itemTitle = tabBarItem[CYLTabBarItemTitle] {
                vc.tabBarItem.title = itemTitle
            }
            if let imageName = tabBarItem[CYLTabBarItemImage] {
                vc.tabBarItem.image = UIImage(named: imageName)
            }
            if let selectedImageName = tabBarItem[CYLTabBarItemSelectedImage] {
                vc.tabBarItem.selectedImage = UIImage(named: selectedImageName)
            }
        }
    }

    // MARK: Badge

    @Published var chatUnreadCount = 0

    /// Unread interaction messages
    var unreadInteractionCount: Int {
        return MomentsServiceInstance?.getUnreadInteractionCount() ?? 0
    }
    /// Whether there are new Moments
    var hasNewPost: Bool {
        return MomentsServiceInstance?.hasNewPost ?? false
    }

    func setupBadgeCount(vc: UIViewController, count: Int) {
        // CYL positions the badge relative to the right edge of its parent view; numeric badges and plain red dots keep their own original offsets.
        vc.cyl_badgeCenterOffset = CGPoint(x: -2, y: 8)
        vc.cyl_badgeFont = .pingFangRegular(ofSize: .bodyExtraSmall)
        vc.cyl_badgeCornerRadius = 8.0
        vc.cyl_badgeMaximumBadgeNumber = 999
        vc.cyl_badgeMargin = 2
        vc.cyl_badgeBackgroundColor = .error6
        vc.cyl_badgeTextColor = .white100
        vc.cyl_showBadgeValue("\(count)", animationType: .none)
        APPILog("Setup badge count: \(count) for \(vc)")
    }

    func setupBadgeRedDot(vc: UIViewController) {
        vc.cyl_badgeCenterOffset = CGPoint(x: -5, y: 5)
        vc.cyl_badgeCornerRadius = 4.0
        vc.cyl_badgeMargin = 2
        vc.cyl_badgeBackgroundColor = .error6
        vc.cyl_showBadge()
        APPILog("Setup badge red dot for \(vc)")
    }

    func updateChatTabBadge() {
        if let chatVC = viewControllers?.value(of: 0) {
            setupBadgeCount(vc: chatVC, count: chatUnreadCount)
        }
        chatRootViewController?.refreshUI(badgeCount: chatUnreadCount)
        APPILog("Update chat tab badge count: \(chatUnreadCount)")
    }

    func updateContactTabBadge() {
        guard let contactVC = viewControllers?.value(of: 1) else {
            return
        }
        let newFriendsCount = ContactServiceInstance()?.newFriendBadgeCount ?? 0
        let groupNotificationCount = ChatServiceInstance()?.groupNotificationBadgeCount ?? 0
        let channelNotificationCount = ChatServiceInstance()?.channelNotificationBadgeCount ?? 0

        APPILog("Update contact tab badge for new friends count: \(newFriendsCount), group notification count: \(groupNotificationCount), channel notification count: \(channelNotificationCount)")
        if newFriendsCount > 0 {
            setupBadgeCount(vc: contactVC, count: newFriendsCount)
        } else if groupNotificationCount > 0 || channelNotificationCount > 0 {
            setupBadgeRedDot(vc: contactVC)
        } else {
            setupBadgeCount(vc: contactVC, count: 0)
        }
    }

    func updateDiscoverTabBadge() {
        guard let discoverVC = viewControllers?.value(of: 2) else {
            return
        }
        let discoverCount = unreadInteractionCount
        // Show the unread interaction count first, then the red dot
        if discoverCount > 0 {
            APPILog("Update discover tab badge count: \(discoverCount)")
            setupBadgeCount(vc: discoverVC, count: discoverCount)
            return
        }
        // New post; show a red dot
        if hasNewPost {
            APPILog("Update discover tab badge red dot for new post")
            setupBadgeRedDot(vc: discoverVC)
            return
        }
        // hide badge
        setupBadgeCount(vc: discoverVC, count: 0)
    }

    func updateTabsBadgesDelay() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            guard let self else { return }
            updateChatTabBadge()
            updateContactTabBadge()
            updateDiscoverTabBadge()
        }
    }

    func updateAppBadgeCount() {
        guard UIApplication.shared.applicationState == .active else { return }
        let count = chatUnreadCount
        if #available(iOS 16.0, *) {
            UNUserNotificationCenter.current().setBadgeCount(count)
        }
        UIApplication.shared.applicationIconBadgeNumber = count
        APPILog("Update app badge count: \(count)")
        extensionService.appBadgeCount = count
        APPILog("Update app badge count in extension service: \(extensionService.appBadgeCount)")
    }

    // MARK: Setup TabBar

    class func rootViewControllers() -> [UINavigationController] {
        let chatRoot = ChatRootNavigationController(rootViewController: ChatRootViewController())
        let contactRoot = ContactRootNavigationController(rootViewController: ContactRootViewController())
        let discoverRoot = DiscoverRootNavigationController(rootViewController: DiscoverRootViewController())
        let mineRoot = MineRootNavigationController(rootViewController: MineRootViewController())
        let viewControllers = [chatRoot, contactRoot, discoverRoot, mineRoot]

        return viewControllers
    }

    class func tabBarItemsAttributesForController() -> [[String: String]] {
        let tabBarItemOne = [CYLTabBarItemTitle: "chats_tab_name".localized,
                             CYLTabBarItemImage: "message_tab_normal",
                             CYLTabBarItemSelectedImage: "message_tab_select"]

        let tabBarItemTwo = [CYLTabBarItemTitle: "contacts_tab_name".localized,
                             CYLTabBarItemImage: "contacts_tab_normal",
                             CYLTabBarItemSelectedImage: "contacts_tab_select"]

        let tabBarItemThree = [CYLTabBarItemTitle: "me_tab_name".localized,
                               CYLTabBarItemImage: "mine_tab_normal",
                               CYLTabBarItemSelectedImage: "mine_tab_select"]

        let discoverTabBarItem = [CYLTabBarItemTitle: "discover_tab_name".localized,
                                  CYLTabBarItemImage: "discover_tab_normal",
                                  CYLTabBarItemSelectedImage: "discover_tab_select"]

        let tabBarItemsAttributes = [tabBarItemOne, tabBarItemTwo, discoverTabBarItem, tabBarItemThree]
        return tabBarItemsAttributes
    }
}
