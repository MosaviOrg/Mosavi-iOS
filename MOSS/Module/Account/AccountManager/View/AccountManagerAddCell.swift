//
//  AccountManagerAddCell.swift
//  MOSS
//

import MossClientUI
import UIKit

class AccountManagerAddCell: BaseTableViewCell {
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        wrapperView.backgroundColor = highlighted ? .bgColorContainerActive : .bgColorContainer
    }

    // MARK: - UI Components
    private let profileImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 6
        imageView.image = .addNewAccount
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.numberOfLines = 1
        label.textColor = .textColorSecondary
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = 20
        paragraphStyle.maximumLineHeight = 20
        label.attributedText = NSAttributedString(string: "multi_account_add_account".localized, attributes: [.paragraphStyle: paragraphStyle])

        return label
    }()

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()

    private let wrapperView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        view.layer.cornerRadius = 8
        return view
    }()

    // MARK: - Setup UI
    override func setupSubviews() {
        contentView.addSubview(wrapperView)
        wrapperView.addSubview(containerView)
        containerView.addSubview(profileImageView)
        containerView.addSubview(titleLabel)
    }
    override func buildConstraints() {
        wrapperView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 0, left: 0, bottom: AccountManagerCellType.cellSpacingHeight, right: 0))
        }

        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16))
        }

        profileImageView.snp.makeConstraints { make in
            make.left.equalToSuperview()
            make.centerY.equalToSuperview()
            make.width.height.equalTo(60)
        }

        titleLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalTo(profileImageView.snp.right).offset(6)
        }
    }
}
