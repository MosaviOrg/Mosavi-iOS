//
//  DiscoverRootNavigationController.swift
//  MOSS
//

import UIKit

class DiscoverRootNavigationController: UINavigationController {

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorPage
    }
}

extension DiscoverRootNavigationController {
    override func pushViewController(_ viewController: UIViewController, animated: Bool) {
        if viewControllers.count == 1 {
            viewController.hidesBottomBarWhenPushed = true
        } else {
            viewController.hidesBottomBarWhenPushed = false
        }
        super.pushViewController(viewController, animated: animated)
    }

    override func popViewController(animated: Bool) -> UIViewController? {
        let popVC = super.popViewController(animated: animated)
        if let squareVC = popVC as? MomentsSquareViewController {
            squareVC.lastPopVCTime = Date().timeIntervalSince1970
        }
        return popVC
    }

    override func setViewControllers(_ viewControllers: [UIViewController], animated: Bool) {
        if viewControllers.count > 1, let lastVC = viewControllers.last {
            lastVC.hidesBottomBarWhenPushed = true
        }
        super.setViewControllers(viewControllers, animated: animated)
    }
}
