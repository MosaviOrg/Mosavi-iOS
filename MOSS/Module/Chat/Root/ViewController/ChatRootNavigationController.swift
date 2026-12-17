//
//  ChatRootNavigationController.swift
//  MOSS
//

import UIKit

class ChatRootNavigationController: UINavigationController {

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorContainer
        self.delegate = self
        interactivePopGestureRecognizer?.delegate = self
    }

}

extension ChatRootNavigationController {
    override func pushViewController(_ viewController: UIViewController, animated: Bool) {
        if viewControllers.count == 1 {
            viewController.hidesBottomBarWhenPushed = true
        } else {
            viewController.hidesBottomBarWhenPushed = false
        }
        super.pushViewController(viewController, animated: animated)
    }

    override func setViewControllers(_ viewControllers: [UIViewController], animated: Bool) {
        if viewControllers.count > 1,
           let lastVC = viewControllers.last {
            lastVC.hidesBottomBarWhenPushed = true
        }
        super.setViewControllers(viewControllers, animated: animated)
    }
}

extension ChatRootNavigationController: UINavigationControllerDelegate, UIGestureRecognizerDelegate {
    func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool) {
        // Navigation libraries may replace the delegate while screens change; keep the swipe-back decision here.
        if interactivePopGestureRecognizer?.delegate !== self {
            interactivePopGestureRecognizer?.delegate = self
        }
    }

    /// Allows the edge swipe back only when there is a screen to go back to and no transition is running.
    /// Starting it on the root screen, or during a push, leaves the navigation stack stuck.
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard gestureRecognizer === interactivePopGestureRecognizer else { return true }
        return viewControllers.count > 1 && transitionCoordinator == nil
    }
}
