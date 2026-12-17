//
//  ChatMessageQuoteView.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit

protocol MessageQuoteViewProtocol: BaseView {
    var quoteModel: MessageModel? { get set }
}

enum QuoteViewType {
    case text
    case image
    case video
    case contact
    case groupCard

    var viewClass: MessageQuoteViewProtocol.Type {
        switch self {
        case .text:
            return MessageQuoteTextView.self
        case .image:
            return MessageQuoteImageView.self
        case .video:
            return MessageQuoteVideoView.self
        case .contact:
            return MessageQuoteContactView.self
        case .groupCard:
            return MessageQuoteGroupCardView.self
        }
    }

    static func viewType(from modelType: MessageModelType) -> Self {
        switch modelType.semanticType {
        case .text:
            return .text
        case .image:
            return .image
        case .video:
            return .video
        case .contact:
            return .contact
        case .groupCard:
            return .groupCard
        case .channelCard:
            return .groupCard
        default:
            return .text
        }
    }
}

class ChatMessageQuoteView: BaseView {

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .componentStroke
        layer.cornerRadius = 4.0
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func prepareForReuse() {
        quoteView?.removeFromSuperview()
        quoteView = nil
    }

    var quoteModel: MessageModel? {
        didSet {
            updateUI()
        }
    }

    private func updateUI() {
        quoteView?.removeFromSuperview()
        quoteView = nil
        setupQuoteView()
    }

    // MARK: UI
    var quoteView: MessageQuoteViewProtocol?
    private func setupQuoteView() {
        guard let quoteModel else { return }
        var viewType = QuoteViewType.viewType(from: quoteModel.messageType)
        // quote message already deleted
        if quoteModel.deletedAt > 0 {
            viewType = .text
        }
        let viewClass = viewType.viewClass
        let quoteView = viewClass.init()
        addSubview(quoteView)
        quoteView.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(MessageCellBaseUI.Quote.lrPadding)
            make.right.equalToSuperview().inset(MessageCellBaseUI.Quote.lrPadding)
            make.top.bottom.equalToSuperview()
        }
        quoteView.quoteModel = quoteModel
        self.quoteView = quoteView
    }

}
