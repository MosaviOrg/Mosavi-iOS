//
//  MessageRecallModel.swift
//  MOSS
//

import MossClientDB
import MossClientUI
import MossKit
import UIKit
import YYText

class MessageRecallModel: MessageModel {
    var reeditData: MessageReeditData?
    var recallText: NSAttributedString?
    var recalledAt: Int64?
    /// Width computed from recallText
    var textWidth: CGFloat = 0

    override var ownerType: MessageOwnerType {
        return .system
    }

    override var quoteText: String {
        return "chat_quoted_recalled".localized
    }

    override var cellQuoteText: String {
        return "chat_quoted_recalled".localized
    }

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)
        recalledAt = entity.extra?.recalledAt
        if let data = entity.extra?.reeditData {
            reeditData = try? MessageReeditData.from(data)
        }
        buildAttributedText()
    }

    func buildAttributedText() {
        recallText = buildText()
    }

    override func calculateLayout() {
        super.calculateLayout()
        layoutModel.containerTBPadding = MessageCellBaseUI.Notification.cellTBPadding
        let lrOffset = MessageCellBaseUI.cellLRInset + MessageCellBaseUI.avatarWH
        let containerMaxWidth = SCREEN_WIDTH - lrOffset * 2.0
        var textMaxWidth = containerMaxWidth
        // Burn-after-reading messages need space reserved for the countdown
        if self.isBARMessage {
            textMaxWidth = containerMaxWidth - MessageCellBaseUI.Notification.countDownWH - MessageCellBaseUI.Notification.labelCountdownSpacing
        }

        let textRect = layoutModel.notificationTextRect(text: recallText?.string ?? "", maxWidth: textMaxWidth)
        var textHeight = ceil(textRect.height)
        // The width computed by YYTextLayout is wrong, so use the textRect result instead
        self.textWidth = ceil(textRect.width)

        let container = YYTextContainer(size: CGSize(width: textMaxWidth, height: CGFloat.greatestFiniteMagnitude))
        if let nsText = recallText, let layout = YYTextLayout.init(container: container, text: nsText) {
            textHeight = ceil(layout.textBoundingSize.height)
        }

        layoutModel.containerSize = .init(width: containerMaxWidth, height: textHeight)
    }

    private func buildText() -> NSAttributedString {
        let mutableText = NSMutableAttributedString()

        let textAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.textColorPlaceholder.resolvedAppearanceColor,
            .font: CHAT_NOTIFICATION_TEXT_FONT
        ]

        if userID == AccountServiceInstance()?.loginPubkey {
            mutableText.append(NSAttributedString(string: "message_recall_inform_self".localized, attributes: textAttributes))
            // append re-edit text if allowed
            appendReeditText(mutableText)
        } else {
            let nameString = (userModel.userName) + " " + "message_recall_inform_other".localized
            mutableText.append(NSAttributedString(string: nameString, attributes: textAttributes))
        }

        mutableText.yy_alignment = .center
        return mutableText
    }

    private func appendReeditText(_ mutableText: NSMutableAttributedString) {
        let currentTime = Int64(Date().currentTimestamp)
        let delayReeditDuration = Int64(AppSettings.Chat.delayReeditDuration)
        guard let recalledAt, currentTime < recalledAt + delayReeditDuration else {
            // Disallow re-edit
            return
        }
        // Add a space before the re-edit text
        mutableText.append(NSAttributedString(string: " "))

        let color: UIColor = UIColor.textColorMoments.resolvedAppearanceColor
        let reeditAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: color,
            .font: CHAT_NOTIFICATION_TEXT_FONT
        ]

        let reeditText = "message_recall_edit_again_btn".localized
        let textRange = NSRange(location: mutableText.length, length: reeditText.count)

        mutableText.append(NSAttributedString(string: reeditText, attributes: reeditAttributes))
        mutableText.yy_setTextHighlight(
            textRange,
            color: color,
            backgroundColor: UIColor.gray5,
            tapAction: { [weak self] _, _, _, _ in
                guard let self = self else { return }
                delegate?.modelDidReedit(model: self)
            }
        )
    }
}
