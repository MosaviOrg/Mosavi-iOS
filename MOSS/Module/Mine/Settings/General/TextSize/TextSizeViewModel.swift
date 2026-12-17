//
//  TextSizeViewModel.swift
//  MOSS
//

import Foundation

enum TextSizeToken: Int, CaseIterable {
    case xs = 14
    case s = 16     // dfault
    case m = 18
    case l = 20
    case xl = 22
    case xxl = 24
    case xxxl = 26
    
    static var defaultToken: TextSizeToken = .s
}

class TextSizeViewModel {
    var sizeToken: TextSizeToken = .defaultToken
    
    init() {
        let textSize = SettingsServiceInstance.appTextSize
        sizeToken = TextSizeToken(rawValue: Int(textSize)) ?? .defaultToken
    }
}
