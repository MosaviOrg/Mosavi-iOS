//
//  MessageMenuView.swift
//  MOSS
//

import UIKit
import SnapKit
import MossKit

class MessageMenuView: BaseMenuView {

    weak var seletedMessageModel: MessageModel?
    weak var seletedMessageCell: ChatMessageBaseCell?

    func canHandle(location: CGPoint) -> Bool {
        return !isHidden && frame.contains(location)
    }

    public func canHandle(model: MessageModel) -> Bool {
        switch model.messageType.semanticType {
        case .text, .contact, .groupCard, .channelCard, .image, .video, .voice, .dmCall, .file:
            return true
        default:
            return false
        }
    }

    public func refresh(
        model: MessageModel,
        textSelectAll: Bool,
        actionFilter: (MessageMenuType) -> Bool
    ) {
        let allowRecall = model.allowRecall
        var data: [MessageMenuType] = []
        switch model.sendStatus {
        case .failed:
            data.append(.delete)
        case .pending:
            data.append(allowRecall ? .recall : .delete)
        default:
            switch model.messageType.semanticType {
            case .text:
                if textSelectAll {
                    data = [.copy, .forward, .quote]
                    data.insert(allowRecall ? .recall : .delete, at: 1)
                } else {
                    data = [.selectAll, .copy]
                }
            case .image, .contact, .groupCard, .channelCard, .file:
                data = [.forward, .quote]
                data.insert(allowRecall ? .recall : .delete, at: 0)
            case .dmCall:
                data = [.quote]
                data.insert(allowRecall ? .recall : .delete, at: 0)
            case .video:
                data = [.silentPlay, .forward, .quote]
                data.insert(allowRecall ? .recall : .delete, at: 1)
            case .voice:
                data = [.quote]
                data.insert(allowRecall ? .recall : .delete, at: 0)

                let playBackType: MessageMenuType = (AudioPlayer.voicePlayBack == .speaker) ? .earpiece : .speaker
                data.insert(playBackType, at: 0)
            default:
                break
            }
        }
        data = data.filter(actionFilter)
        if actionFilter(.block) {
            data.append(.block)
        }
        self.data = data
        collectionView.reloadData()
    }

    func show() {
        alpha = 0.0
        isHidden = false
        UIView.animate(withDuration: 0.25) {
            self.alpha = 1.0
        }
    }

    func dismiss() {
        guard isHidden == false else {
            return
        }
        UIView.animate(withDuration: 0.25) {
            self.alpha = 0.0
        } completion: { _ in
            self.isHidden = true
        }
        if let textCell = seletedMessageCell as? ChatMessageTextCell {
            textCell.textViewUnselectAll()
        }
    }
}
