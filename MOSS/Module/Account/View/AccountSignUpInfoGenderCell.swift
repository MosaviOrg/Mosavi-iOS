//
//  AccountSignUpInfoGenderCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MossNostrKit

extension UserGender {
    /// Return UserGender display string, suah as "Male"
    var displayString: String {
        switch self {
        case .none:
            return ""
        case .male:
            return "gender_option_he".localized
        case .female:
            return "gender_option_she".localized
        }
    }
}

/// Gender cell
class AccountSignUpInfoGenderCell: AccountSignUpInfoCell {

    private var genderType: UserGender = .none
    // MARK: Life cycle
    required init(type: SignUpCellType = .name, viewModel: AccountSignUpViewModel) {
        super.init(type: type, viewModel: viewModel)
        self.rightTextField.removeFromSuperview()
        setupSubview()
        buildConstaints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupSubview() {
        addSubview(rightView)
        rightView.addSubview(rightLabel)
        rightView.addSubview(rightArrowImageView)
    }

    private func buildConstaints() {
        rightView.snp.makeConstraints { make in
            make.left.equalTo(leftLabel.snp.right).offset(16)
            make.top.bottom.right.equalToSuperview()
        }
        rightLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(8)
            make.right.equalTo(rightArrowImageView.snp.left)
            make.verticalEdges.equalToSuperview()
        }
        rightArrowImageView.snp.makeConstraints { make in
            make.width.height.equalTo(24)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview().offset(-8)
        }
    }

    // MARK: Subview
    lazy var rightView: UIView = {
        let view = UIView()
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        view.addGestureRecognizer(tap)
        return view
    }()

    @objc private func handleTap() {
        let vc = GenderSelectSheetViewController.default(genderType: .init(rawValue: self.viewModel.genderType.rawValue)!)
        vc.doneBlock = { [weak self] genderType in
            guard let self else { return }
            self.viewModel.genderType = UserGender(rawValue: genderType.rawValue)!
            self.rightLabel.text = self.viewModel.genderType.displayString
        }
        self.viewController()?.present(vc, animated: true)
    }

    lazy var rightLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangMedium(ofSize: 16)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.text = genderType.displayString
        return label
    }()
    lazy var rightArrowImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .arrowBlack24
        return imageView
    }()
}
