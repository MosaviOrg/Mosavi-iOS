//
//  MessageQuoteTextView.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit

class MessageQuoteTextView: BaseView, MessageQuoteViewProtocol {

    var quoteModel: MessageModel? {
        didSet {
            updateUI()
        }
    }

    private func updateUI() {
        if let deletedAt = quoteModel?.deletedAt, deletedAt > 0 {
            textLabel.text = "chat_quoted_deleted".localized
        } else {
            textLabel.text = quoteModel?.cellQuoteText
        }
    }

    // MARK: UI
    override func setupSubviews() {
        addSubview(textLabel)
    }

    override func buildConstraints() {
        textLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    lazy var textLabel: UILabel = {
        let label = UILabel()
        label.font = CHAT_QUOTE_TEXT_FONT
        label.textColor = .textColorPrimary
        label.numberOfLines = 2
        label.textAlignment = .left
        return label
    }()
}
