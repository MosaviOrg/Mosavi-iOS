//
//  PubkeySearchViewController.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import UIKit
import MossClientRelay
import SnapKit
import MossKit
import MossNostrKit

class PubkeySearchViewController: BaseViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorPage
        searchBar.textField.becomeFirstResponder()
    }

    // MARK: Action
    var searchProfile = GetProfile()
    private func search(with text: String?) {
        guard let text else { return }
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            self.resultView.resultType = .none
            return
        }
        var pubKey: PublicKey?
        if text.isValidNpub {
            pubKey = PublicKey(npub: text)
        } else if text.isValidPubkeyHex {
            pubKey = PublicKey(hex: text)
        }
        guard let pubKey else {
            self.resultView.resultType = .emptyUser
            return
        }
        if pubKey.npub == keyPair.npub || pubKey.hex == keyPair.publicKeyHex {
            self.resultView.resultType = .currUser
            return
        }

        // do search
        let loadingView = MSAlert.loadingToast(from: self)
        loadingView.presentAlert()
        searchProfile.search(pubkey: pubKey.hex) { [weak self] result in
            guard let self else { return }
            DispatchQueue.asyncMain {
                loadingView.dismissAlert()
                switch result {
                case .success(let entity):
                    if let entity {
                        MSLogger.info("PubkeySearchViewController search success \(entity.description)", category: .contact)
                        self.resultView.resultType = .none
                        ContactServiceInstance()?.pushContactProfile(with: entity)
                    } else {
                        MSLogger.info("PubkeySearchViewController search success empty", category: .contact)
                        self.resultView.resultType = .emptyUser
                    }
                case .failure(let error):
                    MSLogger.error("PubkeySearchViewController search failed: \(error)", category: .contact)
                    self.resultView.resultType = .emptyUser
                }
            }
        }
    }

    // MARK: UI
    override func setupSubviews() {
        view.addSubview(searchBar)
        view.addSubview(resultView)
    }

    override func buildConstaints() {
        searchBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.height.equalTo(SearchBaseUI.Bar.height)
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
        }
        resultView.snp.makeConstraints { make in
            make.top.equalTo(searchBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
    }

    lazy var searchBar: PubkeySearchNavigationBar = {
        let bar = PubkeySearchNavigationBar()
        bar.cancelButton.addActionBlock { [weak self] _ in
            guard let self else { return }
            navigationController?.popViewController(animated: true)
        }
        bar.textDidChangedBlock = { [weak self] text in
            guard let self else { return }
            resultView.searchText = text
        }
        bar.searchDidReturnBlock = { [weak self] text in
            guard let self else { return }
            search(with: text)
        }
        bar.searchDidClearBlock = { [weak self] in
            guard let self else { return }
            resultView.resultType = .none
        }
        return bar
    }()
    lazy var resultView: PubkeySearchResultView = {
        let resultView = PubkeySearchResultView()
        resultView.searchingViewDidTappedBlock = { [weak self] in
            self?.search(with: self?.searchBar.searchText)
            self?.searchBar.endEditing(true)
        }
        return resultView
    }()
}

extension PubkeySearchViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
    override var nx_translucentNavigationBar: Bool {
        return true
    }
}
