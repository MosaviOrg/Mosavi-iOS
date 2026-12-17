//
//  ChatSendImageAlert.swift
//  MOSS
//

import UIKit
import MossKit
import LEEAlert

class ChatSendImageAlert {
    static var alertWidth: CGFloat {
        return min(SCREEN_WIDTH * 0.8, 320)
    }

    static func dismissAlert() {
        LEEAlert.close()
    }

    static func show(
        image: UIImage,
        completion: @escaping (Bool) -> Void
    ) {
        let alert = LEEAlert.alert()
        let isDark = SettingsServiceInstance.isDarkInterfaceStyle
        var config = alert.config
            .leeUserInterfaceStyle(isDark ? .dark : .light)
            .leeHeaderInsets(.init(top: 19, left: 24, bottom: 8, right: 24))
            .leeCornerRadius(6.0)
            .leeMaxWidth(alertWidth)
            .leeAddTitle { label in
                label.text = "chat_copy_paste_image".localized
                label.font = .pingFangSemibold(ofSize: .titleMedium)
                label.textColor = .textColorPrimary
                label.textAlignment = .center
            }.leeAddCustomView { view in
                let imageView = UIImageView(image: image)
                let width = alertWidth - 48
                imageView.bounds = .init(x: 0, y: 0, width: width, height: 160.0)
                imageView.contentMode = .scaleAspectFit
                view.view = imageView
            }.leeItemInsets(.init(top: 3, left: 0, bottom: 0, right: 0))
        config = config.leeAddAction { action in
            action.font = .pingFangSemibold(ofSize: .markLarge)
            action.titleColor = .textColorPrimary
            action.title = "universal_cancel_button".localized
            action.borderColor = .componentStroke
            action.borderWidth = UIDevice.onePixel
            action.height = 56.0
            action.clickBlock = {
                completion(false)
                LEEAlert.close()
            }
        }
        config = config.leeAddAction { action in
            action.font = .pingFangSemibold(ofSize: .markLarge)
            action.titleColor = .brand7
            action.title = "universal_send_button".localized
            action.borderColor = .componentStroke
            action.borderWidth = UIDevice.onePixel
            action.height = 56.0
            action.clickBlock = {
                completion(true)
                LEEAlert.close()
            }
        }
        _ = config.leeShow()
    }
}
