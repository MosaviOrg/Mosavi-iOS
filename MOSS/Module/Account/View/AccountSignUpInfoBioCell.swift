//
//  AccountSignUpInfoBioCell.swift
//  MOSS
//

import UIKit
import SnapKit
import MossKit

/// Bio cell
class AccountSignUpInfoBioCell: AccountSignUpInfoCell {

    private(set) var bioText: String? {
        didSet {
            updateBioText()
        }
    }
    
    // MARK: Init
    required init(type: SignUpCellType = .name, viewModel: AccountSignUpViewModel) {
        super.init(type: type, viewModel: viewModel)
        self.rightTextField.removeFromSuperview()
        setupSubview()
        buildConstaints()
        updateBioText()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func updateBioText() {
        if isEmptyString(bioText) {
            rightLabel.text = type.cellPlaceholderString
            rightLabel.textColor = .textColorDisabled
        } else {
            rightLabel.text = bioText
            rightLabel.textColor = .textColorPrimary
        }
        rightLabel.sizeToFit()
        let height = max(cellHeight, rightLabel.height + 8 * 2)
        self.snp.updateConstraints { make in
            make.height.equalTo(height)
        }
    }
    
    private func setupSubview() {
        addSubview(rightView)
        rightView.addSubview(rightLabel)
    }
    
    private func buildConstaints() {
        rightView.snp.makeConstraints { make in
            make.left.equalTo(leftLabel.snp.right).offset(16)
            make.top.bottom.right.equalToSuperview()
        }
        rightLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(8)
            make.right.equalToSuperview().offset(-8)
            make.top.equalToSuperview().offset(8)
            make.bottom.equalToSuperview().offset(-8)
        }
    }
    
    // MARK: Subview
    lazy var rightView: UIView = {
        let view = UIView()
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            guard let self else { return }
            let bioEditVC = AccountSignUpBioEditViewController(bioStr: bioText)
            bioEditVC.modalPresentationStyle = .fullScreen
            bioEditVC.setCloseBlock { [weak self] newBioStr in
                guard let self else { return }
                bioText = newBioStr
                viewModel.inputBio = newBioStr
            }
            viewController()?.present(bioEditVC, animated: true)
        }
        view.addGestureRecognizer(tap)
        return view
    }()
    lazy var rightLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.numberOfLines = 3
        label.text = bioText
        return label
    }()
}
