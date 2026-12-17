//
//  UpgradeAlert.swift
//  MOSS
//

import Foundation
import LEEAlert
import MossKit
import UIKit

/// Version upgrade alert
class VersionUpgradeAlert {
    static var alertWidth: CGFloat {
        return min(SCREEN_WIDTH * 0.85, 360.0)
    }

    public static func dismissAlert() {
        LEEAlert.close()
    }

    public static func showSingleAlert(
        title: String,
        message: [String] = [],
        showCancel: Bool = false,
        showConfirm: Bool = false,
        confirmAction: (() -> Void)? = nil
    ) {
        let alert = LEEAlert.alert()
        let isDark = SettingsServiceInstance.isDarkInterfaceStyle
        var config = alert.config
            .leeUserInterfaceStyle(isDark ? .dark : .light)
            .leeHeaderInsets(.init(top: 20, left: 24, bottom: 20, right: 24))
            .leeCornerRadius(6.0)
            .leeMaxWidth(alertWidth)
            .leeAddCustomView { custom in
                let imageView = UIImageView(image: .upgradeLogo)
                custom.view = imageView
            }.leeAddTitle { label in
                label.text = title
                label.font = .pingFangSemibold(ofSize: .bodyLarge)
                label.textColor = .textColorPrimary
                label.textAlignment = .center
            }.leeItemInsets(.init(top: 8, left: 0, bottom: 16, right: 0))
        let bulletPoint = "•"
        for text in message {
            config = config.leeAddContent { label in
                label.text = "\(bulletPoint) \(text)"
                label.font = .pingFangRegular(ofSize: .bodyMedium)
                label.textColor = .textColorPrimary
                label.textAlignment = .left
                label.lineBreakMode = .byWordWrapping
            }.leeItemInsets(.init(top: 0, left: 0, bottom: 0, right: 0))
        }
        if showCancel {
            config = config.leeAddAction { action in
                action.font = .pingFangSemibold(ofSize: .markLarge)
                action.titleColor = .textColorPrimary
                action.title = "universal_cancel_button".localized
                action.borderColor = .bgColorSecondarycontainerActive
                action.borderWidth = UIDevice.onePixel
                action.height = 56.0
                action.clickBlock = {
                    LEEAlert.close()
                }
            }
        }
        if showConfirm {
            config = config.leeAddAction { action in
                action.font = .pingFangSemibold(ofSize: .markLarge)
                action.titleColor = .brand7
                action.title = "update_popup_prompt_updatable_button_update".localized
                action.borderColor = .bgColorSecondarycontainerActive
                action.borderWidth = UIDevice.onePixel
                action.height = 56.0
                action.isClickNotClose = true
                action.clickBlock = {
                    if let confirmAction {
                        confirmAction()
                    } else {
                        LEEAlert.close()
                    }
                }
            }
        }
        _ = config.leeShow()
    }
}
