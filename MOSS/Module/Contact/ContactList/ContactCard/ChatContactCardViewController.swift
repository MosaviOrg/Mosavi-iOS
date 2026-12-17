//
//  ChatContactCardViewController.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import UIKit

class ChatContactCardViewController: ContactListBaseViewController {

    override func listSelectedContact(pubkey: String) {
        handleContactSelect(pubkey: pubkey)
    }

    override func searchSelectedContact(pubkey: String) {
        handleContactSelect(pubkey: pubkey)
    }

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(_navigationBar)
        super.setupSubviews()
    }

    override func buildConstaints() {
        _navigationBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.height.equalTo(NAVI_BAR_HEIGHT)
        }
        super.buildConstaints()
    }

    override var navigationBar: UIView? {
        return _navigationBar
    }

    lazy var _navigationBar: NavigationBar = {
        let bar = NavigationBar()
        bar.backgroundColor = .bgColorPage
        bar.title = "contacts_title".localized
        bar.cancelButton.addActionBlock { [weak self] _ in
            self?.dismiss(animated: true)
        }
        bar.doneButton.isHidden = true
        return bar
    }()
}

extension ChatContactCardViewController {
    override var nx_translucentNavigationBar: Bool {
        return true
    }
}
