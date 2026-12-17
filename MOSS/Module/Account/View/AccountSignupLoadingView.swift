//
//  AccountSignupLoadingView.swift
//  MOSS
//

import Foundation

class AccountSignupLoadingView: AccountLoadingBaseView {
    var status: AccountSignupLoadingStatus = .loading {
        didSet {
            updateUI()
        }
    }

    override func updateUI() {
        textLabel.text = status.loadingText
    }
}
