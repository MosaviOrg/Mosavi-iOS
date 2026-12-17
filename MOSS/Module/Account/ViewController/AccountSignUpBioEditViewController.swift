//
//  AccountSignUpBioEditViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MossKit

typealias AccountSignUpBioEditCloseBlock = ((String) -> Void)

class AccountSignUpBioEditViewController: BaseViewController {

    public func setCloseBlock(block: @escaping AccountSignUpBioEditCloseBlock) {
        closeBlock = block
    }
    private var closeBlock: AccountSignUpBioEditCloseBlock?
    private let oldBioStr: String?
    
    // MARK: Init
    init(bioStr: String? = "") {
        self.oldBioStr = bioStr
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: Life cycle
    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorContainer
        textView.text = oldBioStr
    }
    
    override func setupSubviews() {
        view.addSubview(navigationBar)
        view.addSubview(textView)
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
    }
    
    // MARK: Subview
    lazy var navigationBar: NavigationBar = {
        let bar = NavigationBar()
        bar.title = "description_tips".localized
        bar.cancelButton.addActionBlock { [weak self] _ in
            self?.dismiss(animated: true)
        }
        bar.doneButton.addActionBlock { [weak self] _ in
            guard let self else { return }
            self.closeBlock?(self.textView.text)
            self.dismiss(animated: true)
        }
        return bar
    }()
    lazy var textView: UITextView = {
        let textView = UITextView()
        textView.layer.cornerRadius = 6.0
        textView.backgroundColor = .bgColorSecondarycontainer
        textView.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        textView.font = UIFont.pingFangRegular(ofSize: 14)
        textView.textColor = .textColorPrimary
        return textView
    }()
}
