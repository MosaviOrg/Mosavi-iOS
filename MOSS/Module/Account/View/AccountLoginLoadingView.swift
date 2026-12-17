//
//  AccountLoginLoadingView.swift
//  MOSS
//

import Foundation
import SnapKit

class AccountLoginLoadingView: AccountLoadingBaseView {
    var status: AccountLoginLoadingStatus = .initialize {
        didSet {
            updateUI()
        }
    }

    override func updateUI() {
        textLabel.text = status.loadingText
    }
}
