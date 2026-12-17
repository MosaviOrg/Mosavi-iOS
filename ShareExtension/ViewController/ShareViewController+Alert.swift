//
//  ShareViewController+Alert.swift
//  MOSS
//

import Foundation
import UIKit

extension ShareViewController {
//    func alertUnsupportedType() {
//        let alert = UIAlertController(title: "msg_unsupported_type_err_title".localized, message: "msg_unsupported_type_err_content".localized, preferredStyle: .alert)
//        let okAction = UIAlertAction(
//            title: "universal_ok_button".localized,
//            style: .default
//        ) { [weak self] _ in
//            self?.dismissView(with: SharedError.unsupportedType)
//        }
//        alert.addAction(okAction)
//        present(alert, animated: true)
//    }

    func showFileCountOverLimitAlert() {
        ExtensionILog("ShareViewController showFileCountOverLimitAlert")
        let title = String(format: "se_max_file_share_limit_ios".localized, "\(limitConfig.maxNumberOfSharedFiles)")
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)
        let okAction = UIAlertAction(
            title: "universal_ok_button".localized,
            style: .default
        ) { [weak self] _ in
            self?.dismissView(with: SharedError.fileCountOverLimit)
        }
        alert.addAction(okAction)
        present(alert, animated: true)
    }

    func showFileSizeOverLimitAlert() {
        ExtensionILog("ShareViewController showFileSizeOverLimitAlert")
        let alert = UIAlertController(
            title: "img_video_too_large_title_ios".localized,
            message: "img_video_too_large_content_ios".localized,
            preferredStyle: .alert
        )
        let okAction = UIAlertAction(
            title: "universal_ok_button".localized,
            style: .default
        ) { [weak self] _ in
            self?.dismissView(with: SharedError.fileSizeOverLimit)
        }
        alert.addAction(okAction)
        present(alert, animated: true)
    }
}
