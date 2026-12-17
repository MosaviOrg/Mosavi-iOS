//
//  UserMomentsViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

class UserMomentsViewController: MomentsFeedViewController {

    let pubkey: String
    let userEntity: UserMetadataEntity?
    init(pubkey: String) {
        self.pubkey = pubkey
        self.userEntity = UserMetadataOpr.shared.find(pubkey: pubkey)
        super.init()
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var isSelf: Bool {
        return pubkey == AccountServiceInstance()?.loginPubkey
    }

    // MARK: - Override

    override var source: MomentsPostSource {
        return .user(pubkey)
    }

    override var momentsTitle: String? {
        return userEntity?.aliasUserName
    }

    override var momentsPubkey: String? {
        return pubkey
    }

    override func cameraButtonTapped() {
        momentsPublishService?.startPublish(enterFrom: .user)
    }

    override var rightBarButtonItem: UIBarButtonItem? {
        if isSelf {
            return makeRightNavigationBarButtonItem([moreButton, cameraItem], spacing: 12.0)
        }
        return nil
    }

    override func adjustNavigationBar(offsetY: CGFloat) {
        let dismissAlpha = MomentsFeedHeaderCell.dismissAlpha(offset: offsetY)
        if dismissAlpha <= 1 {
            moreButton.alpha = dismissAlpha
            moreButton.image = .more24
        }
        let showAlpha = MomentsFeedHeaderCell.showAlpha(offset: offsetY)
        if showAlpha > 0 {
            moreButton.alpha = showAlpha
            moreButton.image = .moreBlack24
        }
        super.adjustNavigationBar(offsetY: offsetY)
    }

    // MARK: - Action

    @objc func moreButtonTapped() {
        MMILog("Self moments feed more button tapped")
        MSSheet.showSheetWithoutTitle(from: self) { sheet in
            sheet.addItemView(
                title: "moments_interactions_list_more_sheet_notifications_title".localized,
                dismissAnimated: false
            ) { [weak self] in
                self?.enterMomentsMessagePage()
            }
            sheet.addSeparatorView()
            sheet.addCancelItemView()
        }
    }

    func enterMomentsMessagePage() {
        let config = MomentsMessageViewController.Configuration(type: .all)
        let messageVC = MomentsMessageViewController(config: config)
        navigationController?.pushViewController(messageVC, animated: true)
    }

    lazy var moreButton: CustomButton = {
        let button = CustomButton()
        button.image = .more24
        button.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        button.addTarget(self, action: #selector(moreButtonTapped), for: .touchUpInside)
        button.snp.makeConstraints { make in
            make.width.height.equalTo(24.0).priority(.high)
        }
        return button
    }()
}
