//
//  TextViewMenuView.swift
//  MOSS
//

import MossClientUI
import SnapKit
import MossKit

class TextViewMenuView: BaseMenuView {

    /// Singleton instance of TextViewMenuView
    static var shared: TextViewMenuView = {
        let view = TextViewMenuView()
        view.didSelectedMenu = { [weak view] type in
            guard let view else { return }
            view.menuViewDidSelected(type: type)
        }
        return view
    }()

    static var isShowing: Bool {
        return shared.superview != nil && !shared.isHidden
    }

    static func canHandle(location: CGPoint) -> Bool {
        return isShowing && shared.frame.contains(location)
    }

    weak var textView: ChatMessageTextView?

    func refresh(textSelectAll: Bool) {
        var data: [MessageMenuType] = []
        if !textSelectAll {
            data.append(.selectAll)
        }
        data.append(.copy)
        self.data = data
        collectionView.reloadData()
    }

    func show(in view: UIView, textView: ChatMessageTextView) {
        self.textView = textView
        view.addSubview(self)
        alpha = 0.0
        isHidden = false
        updateLayout()
        UIView.animate(withDuration: 0.25) {
            self.alpha = 1.0
        }
    }

    func dismiss() {
        UIView.animate(withDuration: 0.25) {
            self.alpha = 0.0
        } completion: { _ in
            self.isHidden = true
            self.removeFromSuperview()
        }
        textView?.textViewUnselectAll()
        textView = nil
    }

    private func updateLayout() {
        guard let view = superview, let textView else { return }
        let rect = textView.frame
        let convertedRect = textView.convert(rect, to: view)

        self.centerX = view.width / 2.0
        let viewHeight = view.height - view.safeAreaInsets.top - view.safeAreaInsets.bottom
        let topOffset = height + view.safeAreaInsets.top
        let bottomOffset = viewHeight - view.safeAreaInsets.bottom
        if convertedRect.minY >= topOffset {
            if convertedRect.minY >= viewHeight - height {
                self.bottom = bottomOffset
            } else {
                self.bottom = convertedRect.minY
            }
        } else {
            if convertedRect.maxY <= viewHeight - height {
                self.top = convertedRect.maxY
            } else {
                self.bottom = bottomOffset
            }
        }
    }

    private func menuViewDidSelected(type: MessageMenuType) {
        switch type {
        case .copy:
            let selectedtRange = textView?.textView.selectedTextRange
            if let selectedtRange, selectedtRange.isEmpty == false {
                let selectedText = textView?.textView.text(in: selectedtRange)
                UIPasteboard.general.string = selectedText
            } else {
                let text = textView?.textView.text
                UIPasteboard.general.string = text
            }
            dismiss()
            MSAlert.showCopiedToast()
            textView?.textViewUnselectAll()
        case .selectAll:
            refresh(textSelectAll: true)
            updateLayout()
            textView?.textViewSelectAll()
        default:
            break
        }
    }
}
