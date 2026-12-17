//
//  ForwardContactListViewController.swift
//  MOSS
//

import MossClientUI
import MossKit
import NXNavigationExtension

class ForwardContactListViewController: ContactListBaseViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "se_select_contacts_page_title".localized
    }

    override var listViewBottomInset: CGFloat {
        return 54.0 + SAFE_AREA_INSETS.bottom
    }

    override var listViewType: ContactListTableView.ViewType {
        return .multiSelect
    }

    override var searchViewType: SearchResultViewConfiguration.ViewType {
        return .multiSelect
    }

    override func listSelectedContact(pubkey: String) {
        config.completeContactSelect?(pubkey)
    }

    override func searchSelectedContact(pubkey: String) {
        tableView.didSelectContact(pubkey: pubkey)
        config.completeContactSelect?(pubkey)
    }

    var hideNavigationBar: Bool = false
    override func beginSearch() {
        self.hideNavigationBar = true
        self.nx_setNeedsNavigationBarAppearanceUpdate()
        super.beginSearch()
    }

    override func endSearch() {
        self.hideNavigationBar = false
        self.nx_setNeedsNavigationBarAppearanceUpdate()
        super.endSearch()
    }
}

extension ForwardContactListViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }

    override var nx_useSystemBackButton: Bool {
        return hideNavigationBar
    }

    override var nx_translucentNavigationBar: Bool {
        return hideNavigationBar
    }
}
