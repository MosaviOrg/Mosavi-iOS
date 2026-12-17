//
//  RelayAddViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MossKit
import MossNostrKit

class RelayAddViewController: BaseViewController {

    typealias RelayAddDoneBlock = ((URL) -> Void)
    public var doneBlock: RelayAddDoneBlock?
    
    private var inputText: String? {
        didSet {
            do {
                _ = try inputText?.validateRelayURLString()
                self.navigationBar.doneButton.alpha = 1.0
                self.tipLabel.isHidden = true
            } catch {
                self.navigationBar.doneButton.alpha = 0.3
                self.tipLabel.isHidden = isEmptyString(inputText)
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorContainer
    }
    
    override func setupSubviews() {
        view.addSubview(navigationBar)
        view.addSubview(textView)
        view.addSubview(tipLabel)
    }
    
    override func buildConstaints() {
        navigationBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.height.equalTo(NAVI_BAR_HEIGHT)
        }
        textView.snp.makeConstraints { make in
            make.top.equalTo(navigationBar.snp.bottom).offset(8)
            make.left.equalToSuperview().offset(16)
            make.right.equalToSuperview().offset(-16)
            make.height.equalTo(240)
        }
        tipLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(textView.snp.bottom).offset(24)
        }
    }

    // MARK: Subview
    lazy var navigationBar: NavigationBar = {
        let bar = NavigationBar()
        bar.title = "relays_add_relay_title".localized
        bar.cancelButton.addActionBlock { [weak self] _ in
            self?.dismiss(animated: true)
        }
        bar.doneButton.addActionBlock { [weak self] _ in
            guard let self else { return }
            if let url = try? inputText?.validateRelayURLString().normalize() {
                self.doneBlock?(url)
                self.dismiss(animated: true)
            }
        }
        bar.doneButton.alpha = 0.3
        return bar
    }()
    lazy var textView: UITextView = {
        let textView = UITextView()
        textView.layer.cornerRadius = 6.0
        textView.backgroundColor = .bgColorSecondarycontainer
        textView.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        textView.font = UIFont.pingFangRegular(ofSize: 14)
        textView.textColor = .textColorPrimary
        textView.delegate = self
        return textView
    }()
    lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.pingFangRegular(ofSize: .bodySmall)
        label.text = "relays_add_error".localized
        label.textColor = .error6
        label.textAlignment = .center
        label.isHidden = true
        return label
    }()
}

extension RelayAddViewController: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if text == "\n" {
            textView.resignFirstResponder()
            return false
        }
        return true
    }
    func textViewDidChange(_ textView: UITextView) {
        inputText = textView.text
    }
}
