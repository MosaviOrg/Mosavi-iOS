//
//  MomentsPostInputBar+Observer.swift
//  MOSS
//

import MossKit

extension MomentsPostInputBar {
    func addObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShowNotification(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHideNotification(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    func removeObservers() {
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    @objc func keyboardWillShowNotification(_ notification: Notification) {
        let userInfo = notification.userInfo
        let keyboardFrame = userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
        if let keyboardHeight = keyboardFrame?.height {
            self.keyboardHeight = keyboardHeight
            onKeyboardShow()
        }
    }

    @objc func keyboardWillHideNotification(_ notification: Notification) {
        self.keyboardHeight = 0
        onKeyboardHide()
    }

    func onKeyboardShow() {
        guard keyboardHeight > 0 else { return }
        delegate?.inputBarWillShow(self)
        let offset = -(keyboardHeight + keyboardOffset)
        UIView.animate(withDuration: 0.25) {
            self.transform = CGAffineTransform(translationX: 0, y: offset)
        }
    }

    func onKeyboardHide() {
        delegate?.inputBarWillDismiss(self)
        UIView.animate(withDuration: 0.25) {
            self.transform = .identity
        }
    }
}
