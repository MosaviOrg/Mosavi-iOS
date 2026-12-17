//
//  ChatRemarkViewController+Action.swift
//  MOSS
//

import Foundation

extension ChatRemarkViewController {
    func useDisplayNameAction() {
        remarkView.textField.text = context.displayName
    }

    @objc
    func doneButtonAction() {
        remarkView.textField.resignFirstResponder()
        let remark = remarkView.textField.text?.trimmed
        context.saveRemark(remark)
        navigationController?.popViewController(animated: true)
    }
}
