//
//  MessageNotificationModel.swift
//  MOSS
//

import MossClientDB
import MossClientUI
import MossKit
import MossNostrKit
import UIKit
import YYText

class MessageNotificationModel: MessageModel {
    var modelType: ModelType = .notification(notificationMessage: nil)

    var notificationText: String?

    var nsNotificationText: NSAttributedString?

    /// Exact range for highlighting actionText (avoids false matches when a nickname contains the keyword)
    var actionTextRange: NSRange?

    var actionTextColor: UIColor {
        return .friend3
    }

    var extra: MessageExtra?

    var textSize: CGSize = .zero

    // MARK: - Override

    override var ownerType: MessageOwnerType {
        return .system
    }

    override func updateWithEntity(entity: MessageEntity) {
        super.updateWithEntity(entity: entity)
        extra = entity.extra
        var text = entity.plaintext
        switch entity.type {
        case .deletedHint:
            text.append(" " + "chat_single_content_deleted_add".localized)
            modelType = .deletedHint
            notificationText = text
            actionTextRange = (text as NSString).range(of: "chat_single_content_deleted_add".localized)
        case .startChatHint:
            modelType = .startChatHint
            notificationText = "chat_single_content_new_added_self_ios".localized
        case .disappearing:
            modelType = .disappearing
            notificationText = entity.formatDisappearingHintText(lastUserName: nil, chatID: chatID, chatType: chatType)
        case .notification:
            let result = entity.formatNotificationText(chatId: chatID)
            notificationText = result.text
            actionTextRange = result.actionRange

            let notificationMessage = try? text.parse(to: NotificationMessage.self)
            modelType = .notification(notificationMessage: notificationMessage)
        default:
            notificationText = text
        }
        self.nsNotificationText = buildNSNotificationText()
    }

    let lrOffset = MessageCellBaseUI.cellLRInset + MessageCellBaseUI.avatarWH
    override func calculateLayout() {
        super.calculateLayout()
        layoutModel.containerTBPadding = MessageCellBaseUI.Notification.cellTBPadding
        let maxWidth = SCREEN_WIDTH - lrOffset * 2.0
        let textMaxWidth = maxWidth

        var textHeight: CGFloat = 0
        var textWidth: CGFloat = 0

        let container = YYTextContainer(size: CGSize(width: textMaxWidth, height: CGFloat.greatestFiniteMagnitude))
        if let nsNotificationText,
           let layout = YYTextLayout.init(container: container, text: nsNotificationText) {
            textHeight = ceil(layout.textBoundingSize.height)
            textWidth = ceil(layout.textBoundingSize.width)
        }

        textSize = CGSize(width: textWidth, height: textHeight)
        let size: CGSize = .init(width: maxWidth, height: textHeight)
        layoutModel.containerSize = size
    }

    // MARK: - Private

    private func buildNSNotificationText() -> NSAttributedString? {
        guard let notificationText else {
            return nil
        }
        let attributedString = NSMutableAttributedString()

        switch modelType {
        case .disappearing:
            // Add the clock icon as an attachment
            appendClockImage(to: attributedString)
        default:
            break
        }
        // Add the notification text
        let textAttachment = NSMutableAttributedString(string: notificationText)
        attributedString.append(textAttachment)

        attributedString.yy_font = CHAT_NOTIFICATION_TEXT_FONT
        attributedString.yy_color = .textColorPlaceholder.resolvedAppearanceColor
        // Setting .center would make the width calculation inaccurate
        // attributedString.yy_alignment = .center
        return attributedString
    }

    /// Notification messages for turning burn after reading on/off need an icon before the text
    private func appendClockImage(to attributedString: NSMutableAttributedString) {
        guard let barNotificationState = extra?.barNotificationState else {
            return
        }

        let clockImage: UIImage
        switch barNotificationState {
        case .open:
            clockImage = .clock
        case .close:
            clockImage = .clockDisabled
        }

        let imageAttachment = NSMutableAttributedString.yy_attachmentString(
            withEmojiImage: clockImage,
            fontSize: MessageCellBaseUI.Notification.emojiSize
        )
        if let imageAttachment {
            attributedString.append(imageAttachment)
        }

        // Add spacing
        let spaceString = NSAttributedString(string: " ")
        attributedString.append(spaceString)
    }
}
