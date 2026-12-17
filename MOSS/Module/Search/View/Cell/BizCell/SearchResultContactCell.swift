//
//  SearchResultContactCell.swift
//  MOSS
//

import UIKit

class SearchResultContactCell: SearchResultBizCell {

    var contactModel: SearchUserModel? {
        return baseModel as? SearchUserModel
    }

    var groupModel: SearchGroupModel? {
        return baseModel as? SearchGroupModel
    }

    var channelModel: SearchChannelModel? {
        return baseModel as? SearchChannelModel
    }

    override func updateUI() {
        super.updateUI()
        descLabel.font = SEARCH_DESC_FONT
        descLabel.textColor = .textColorPrimary
        if let contactModel {
            titleLabel.attributedText = contactModel.titleAttributeText
            updateDescLabel(
                text: contactModel.descText,
                attributedText: contactModel.descAttributeText
            )
        }
        if let groupModel {
            titleLabel.attributedText = groupModel.titleAttributeText
            updateDescLabel(
                text: groupModel.descText,
                attributedText: groupModel.descAttributeText
            )
        }
        if let channelModel {
            titleLabel.attributedText = channelModel.titleAttributeText
            if channelModel.memberCount != nil {
                descLabel.textColor = .textColorPlaceholder
            }
            updateDescLabel(
                text: channelModel.descText,
                attributedText: channelModel.descAttributeText
            )
        }
    }

    private func updateDescLabel(
        text: String?,
        attributedText: NSAttributedString?
    ) {
        if let attributedText {
            descLabel.attributedText = attributedText
        } else {
            descLabel.attributedText = nil
            descLabel.text = text
        }
    }
}
