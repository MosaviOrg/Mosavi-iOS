//
//  StartUpRootViewController.swift
//  MOSS
//

import NXNavigationExtension
import UIKit

/// App startUp root vc when user not login
class StartUpRootViewController: UINavigationController {

    init() {
        let accountList = AccountServiceInstance()?.accountList

        if let accountList, accountList.count > 0,
           let accountManagerVC = AccountServiceInstance()?.buildAccountManagerVC() {
            super.init(rootViewController: accountManagerVC)
        } else {
            let welcomeVC = StartUpWelcomeViewController()
            super.init(rootViewController: welcomeVC)
        }
    }

    deinit {
        APPILog("StartUpRootViewController deinit")
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        view.backgroundColor = UIColor.white
    }
}
