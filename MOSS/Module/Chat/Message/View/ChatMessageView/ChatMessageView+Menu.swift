//
//  ChatMessageView+Menu.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation

extension ChatMessageView {

    func showMenuView(cell: ChatMessageBaseCell, textSelectAll: Bool = true) {
        guard let model = cell.cellModel,
              let indexPath = tableView.indexPath(for: cell) else {
            return
        }
        guard menuView.canHandle(model: model) else {
            return
        }
        let rect = tableView.rectForRow(at: indexPath)
        let convertedRect = tableView.convert(rect, to: tableView.superview)
        let actionFilter: (MessageMenuType) -> Bool = { [weak self] type in
            self?.delegate?.messageMenu(model: model, shouldShow: type) ?? true
        }
        menuView.refresh(
            model: model,
            textSelectAll: textSelectAll,
            actionFilter: actionFilter
        )
        menuView.seletedMessageModel = model
        menuView.seletedMessageCell = cell

        // set horizon origin
        if model.ownerType == .`self` {
            menuView.right = cell.containerView.right
        } else {
            menuView.left = cell.containerView.left
        }
        // set vertically origin
        if convertedRect.minY >= menuView.height {
            menuView.bottom = convertedRect.minY
        } else {
            if convertedRect.maxY <= self.height - menuView.height {
                menuView.top = convertedRect.maxY
            } else {
                menuView.bottom = self.height
                menuView.centerX = self.width / 2.0
            }
        }
        menuView.show()
    }

    func dismissMenuView() {
        TextViewMenuView.shared.dismiss()
        menuView.dismiss()
    }

    func menuViewDidSelected(type: MessageMenuType) {
        guard let model = menuView.seletedMessageModel else {
            return
        }
        switch type {
        case .copy:
            if let textCell = menuView.seletedMessageCell as? ChatMessageTextCell {
                textCell.textViewCopy()
            }
            dismissMenuView()
        case .selectAll:
            if let textCell = menuView.seletedMessageCell as? ChatMessageTextCell {
                showMenuView(cell: textCell)
                textCell.textViewSelectAll()
            }
        case .forward:
            forwardWithModel(model: model)
            dismissMenuView()
        case .recall:
            recallWithModel(model: model)
            dismissMenuView()
        case .delete:
            deleteWithModel(model: model)
            dismissMenuView()
        case .quote:
            quoteWithModel(model: model)
            dismissMenuView()
        case .block:
            blockWithModel(model: model)
            dismissMenuView()
        case .speaker, .earpiece:
            voicePlaybackWithModel(model: model)
            dismissMenuView()
        case .silentPlay:
            silentPlayWithModel(model: model)
            dismissMenuView()
        }
    }

    // MARK: - Private

    private func copyWithModel(model: MessageModel) {
        guard let textModel = model as? MessageTextModel else {
            return
        }
        UIPasteboard.general.string = textModel.text
        MSAlert.showCopiedToast()
    }

    private func forwardWithModel(model: MessageModel) {
        delegate?.messageMenu(model: model, didSelect: .forward)
    }

    private func recallWithModel(model: MessageModel) {
        delegate?.messageMenu(model: model, didSelect: .recall)
    }

    private func deleteWithModel(model: MessageModel) {
        delegate?.messageMenu(model: model, didSelect: .delete)
    }

    private func quoteWithModel(model: MessageModel) {
        delegate?.messageMenu(model: model, didSelect: .quote)
    }

    private func blockWithModel(model: MessageModel) {
        delegate?.messageMenu(model: model, didSelect: .block)
    }

    private func voicePlaybackWithModel(model: MessageModel) {
        delegate?.messageMenu(model: model, didSelect: .speaker)
    }

    private func silentPlayWithModel(model: MessageModel) {
        // begin video play but set volume 0
        delegate?.messageMenu(model: model, didSelect: .silentPlay)
    }
}
