//
//  AccountBaseUI.swift
//  MOSS
//

import Foundation
import MossClientUI
import YYText
import SnapKit
import MossKit
import MossClientNet

struct AccountBaseUI {
    public static func protocolLabel() -> YYLabel {
        let label = YYLabel()
        label.attributedText = AccountBaseUI.protocoloAttrStr()
        label.numberOfLines = 0
        label.textVerticalAlignment = .bottom
        label.isUserInteractionEnabled = true
        label.textTapAction = { _, _, _, _ in
            enterTermsOfService()
        }
        return label
    }

    public static func protocoloAttrStr() -> NSAttributedString? {
        let str = "tos_instruction".localized
        let linkStr = "tos_link".localized
        guard let range = str.range(of: "EULA") else {
            return nil
        }
        let newString = str.replacingCharacters(in: range, with: linkStr)
        let attrStr = NSMutableAttributedString(string: newString)
        attrStr.yy_font = .pingFangRegular(ofSize: .bodyMedium)
        attrStr.yy_color = UITraitCollection.current.userInterfaceStyle == .dark ?
            .white.withAlphaComponent(0.55) :
            .black.withAlphaComponent(0.4)
        attrStr.yy_alignment = .center
        if let linkRange = newString.range(of: linkStr) {
            let nsRange = NSRange(linkRange, in: attrStr.string)
            attrStr.yy_setColor(.brand7, range: nsRange)
        }
        return attrStr
    }

    private static func enterTermsOfService() {
        let appLanguage = SettingsServiceInstance.appLanguage
        let baseUrl = NetworkTool.baseUrl
        let urlString = baseUrl + "/termsofservice/\(appLanguage)"
        let configuration = WebViewManagerConfiguration(
            fromViewController: Responder.topViewController,
            urlString: urlString
        )
        let manager = WebViewManager(with: configuration)
        manager.presentWebView()
    }

    public static func nextButton() -> CustomButton {
        let button = CustomButton()
        button.titleText = "sign_in_start_button".localized
        button.titleFont = .pingFangSemibold(ofSize: 17)
        button.titleColor = .white100
        button.backgroundColor = .brand7
        button.cornerRadius = 4
        return button
    }
}
