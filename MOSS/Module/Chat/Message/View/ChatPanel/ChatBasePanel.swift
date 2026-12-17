//
//  ChatBasePanel.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import SnapKit

class ChatBasePanel: BaseView, ChatPanelProtocol {

    weak var delegate: ChatPanelDelegate?
    var isShowing: Bool = false
    var panelHeight: CGFloat {
        return 0.0
    }

    let chatId: String
    let chatType: ChatType
    init(chatId: String, chatType: ChatType) {
        self.chatId = chatId
        self.chatType = chatType
        super.init(frame: .zero)
        backgroundColor = .bgColorEnter
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func showInView(view: UIView, with animation: Bool) {
        if isShowing {
            return
        }
        isShowing = true
        delegate?.chatPanelWillShow(panel: self, animated: animation)
        view.addSubview(self)
        self.snp.remakeConstraints { make in
            make.left.right.equalToSuperview()
            make.height.equalTo(panelHeight)
            make.bottom.equalToSuperview().offset(panelHeight)
        }
        view.layoutIfNeeded()
        if animation {
            UIView.animate(withDuration: ChatMessageBaseUI.Panel.animationDuration) {
                self.snp.updateConstraints { make in
                    make.bottom.equalToSuperview()
                }
                view.layoutIfNeeded()
                self.delegate?.chatPanel(panel: self, didChangedHeight: self.panelHeight)
            } completion: { _ in
                self.delegate?.chatPanelDidShow(panel: self, animated: animation)
            }
        } else {
            self.snp.updateConstraints { make in
                make.bottom.equalToSuperview()
            }
            view.layoutIfNeeded()
            self.delegate?.chatPanel(panel: self, didChangedHeight: self.panelHeight)
            self.delegate?.chatPanelDidShow(panel: self, animated: animation)
        }
    }

    func dismiss(with animation: Bool = true) {
        guard isShowing else {
            removeFromSuperview()
            return
        }
        isShowing = false
        delegate?.chatPanelWillHide(panel: self, animated: animation)
        if animation {
            UIView.animate(withDuration: ChatMessageBaseUI.Panel.animationDuration) {
                self.snp.updateConstraints { make in
                    make.bottom.equalToSuperview().offset(self.panelHeight)
                }
                self.superview?.layoutIfNeeded()
            } completion: { _ in
                self.removeFromSuperview()
                self.delegate?.chatPanelDidHide(panel: self, animated: animation)
            }
        } else {
            removeFromSuperview()
            delegate?.chatPanelDidHide(panel: self, animated: animation)
        }
    }
}
