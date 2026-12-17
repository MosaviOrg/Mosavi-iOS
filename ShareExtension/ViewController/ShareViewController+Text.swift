//
//  ShareViewController+Text.swift
//  MOSS
//

import Foundation

extension ShareViewController {

    func processText(_ provider: AttachMentProvider) -> Bool {
        let attachment = provider.attachment
        let typeIdentifier: String
        if attachment.hasItemConformingToTypeIdentifier(Defines.plainTextType) {
            typeIdentifier = Defines.plainTextType
        } else if attachment.hasItemConformingToTypeIdentifier(Defines.textType) {
            typeIdentifier = Defines.textType
        } else {
            return false
        }

        dispatchGroup.enter()

        attachment.loadItem(forTypeIdentifier: typeIdentifier) { [weak self] (item, error) in
            guard let self else {
                return
            }
            defer {
                self.dispatchGroup.leave()
            }
            let text: String?
            if let string = item as? String {
                text = string
            } else if let attributedText = item as? NSAttributedString {
                text = attributedText.string
            } else {
                text = nil
            }
            guard let text else {
                return
            }

            let plainText = text.trimmingCharacters(in: .whitespacesAndNewlines)
            if !plainText.isEmpty {
                sharedTexts.append(plainText)
                viewModel.plainText = plainText
            }
        }

        return true
    }
}
