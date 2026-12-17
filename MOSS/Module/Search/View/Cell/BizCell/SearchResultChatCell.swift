//
//  SearchResultChatCell.swift
//  MOSS
//

import Foundation

class SearchResultChatCell: SearchResultBizCell {

    var chatModel: SearchChatModel? {
        return baseModel as? SearchChatModel
    }

    override func updateUI() {
        super.updateUI()
        descLabel.font = SEARCH_DESC_FONT
        descLabel.textColor = .textColorPlaceholder
        descLabel.text = chatModel?.descText
    }
}
