//
//  SearchResultMultiContactCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import MossKit
import SnapKit

private extension SearchBaseModel.DisableReason {
    var titleIcon: UIImage {
        switch self {
        case .currentUserAnonymousInChannel:
            return .channelMemberAnonymous
        case .channelAllMuted:
            return .channelAllMuted
        }
    }
}

class SearchResultMultiContactCell: SearchResultContactCell {

    func didSelectedCell() {
        baseModel?.reverseMultiSelectState()
        updateUI()
    }

    override func updateUI() {
        super.updateUI()
        if let baseModel {
            updateDisableIconIfNeeded(model: baseModel)
            updateState(model: baseModel)
        }
    }

    private func updateDisableIconIfNeeded(model: SearchBaseModel) {
        guard let disableIcon = model.disableReason?.titleIcon,
              let titleText = channelModel?.titleAttributeText else {
            return
        }
        let result = NSMutableAttributedString(attributedString: titleText)
        let attachment = NSTextAttachment()
        attachment.image = disableIcon
        attachment.bounds = CGRect(x: 0, y: -3.0, width: 20.0, height: 20.0)
        result.append(NSAttributedString(string: " "))
        result.append(NSAttributedString(attachment: attachment))
        titleLabel.attributedText = result
    }

    private func updateState(model: SearchBaseModel) {
        switch model.multiSelectState {
        case .disable, .disabledUnselected:
            selectImageView.image = .groupMemberUnselect
            contentView.alpha = SettingsServiceInstance.isDarkInterfaceStyle ? 0.5 : 0.3
        case .unselect:
            selectImageView.image = .groupMemberUnselect
            contentView.alpha = 1.0
        case .select:
            selectImageView.image = .groupMemberSelect
            contentView.alpha = 1.0
        }
    }

    override func setupSubviews() {
        super.setupSubviews()
        contentView.addSubview(selectImageView)
    }

    override func buildConstraints() {
        super.buildConstraints()
        let lrPadding = SearchBaseUI.Cell.lrPadding
        selectImageView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(lrPadding)
            make.width.height.equalTo(20)
            make.centerY.equalToSuperview()
        }
        avatarImageView.snp.remakeConstraints { make in
            make.left.equalTo(selectImageView.snp.right).offset(lrPadding)
            make.width.height.equalTo(SearchBaseUI.Cell.avatarWH)
            make.centerY.equalToSuperview()
        }
    }

    lazy var selectImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .groupMemberUnselect
        return imageView
    }()
}
