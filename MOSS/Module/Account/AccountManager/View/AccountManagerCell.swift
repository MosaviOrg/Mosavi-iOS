//
//  AccountManagerCell.swift
//  MOSS
//

import MossClientUI
import MossClientNet
import MossKit
import SnapKit

protocol AccountManagerCellDelegate: AnyObject {
    func didClearAccount(pubkeyHex: String)
}

class AccountManagerCell: BaseTableViewCell {
    struct CellData {
        var account: UserAccount
        var isActive: Bool
        var isEditing: Bool
    }

    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        wrapperView.backgroundColor = highlighted ? .bgColorContainerActive : .bgColorContainer
    }

    var userAccount: UserAccount?
    var delegate: AccountManagerCellDelegate?

    // MARK: - Configuration
    func bind(with data: CellData) {
        let account = data.account
        let isActive = data.isActive
        let isEditing = data.isEditing
        userAccount = account
        nameLabel.text = account.metadata?.userName
        npubLabel.text = account.keyPair?.npub
        statusLabel.text = "multi_account_logged_in".localized
        // Make the text transparent to hide it
        statusLabel.textColor = isActive ? .brand7 : .clear
        profileImageView.sd_setImage(with: account.metadata?.pictureURL, placeholderImage: .defaultAvatar)
        // If not logged in and in edit state, show the clear button
        if !isActive && isEditing {
            clearButton.isHidden = false
        } else {
            clearButton.isHidden = true
        }
    }

    @objc func clearButtonAction() {
        guard let pubkey = userAccount?.keyPair?.publicKeyHex else {
            return
        }
        let username = userAccount?.metadata?.userName ?? ""
        MSAlert.showAlert(
            title: "multi_account_edit_accounts_clear_popup_desc".localized + " \(username)",
            rightActionTitle: "multi_account_edit_accounts_clear_popup_button".localized,
            rightActionColor: .error6,
            rightHandler: { [weak self] in
                guard let self else { return }
                delegate?.didClearAccount(pubkeyHex: pubkey)
            }
        )
    }

    // MARK: - UI Components
    private let profileImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 6
        return imageView
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.numberOfLines = 1
        label.textColor = .textColorSecondary
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.minimumLineHeight = 20
        paragraphStyle.maximumLineHeight = 20
        label.attributedText = NSAttributedString(string: "name", attributes: [.paragraphStyle: paragraphStyle])

        return label
    }()

    private let npubLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.numberOfLines = 1  // Allow multiple lines
        label.lineBreakMode = .byWordWrapping
        label.textColor = .textColorPrimary
        label.lineBreakMode = .byTruncatingMiddle  // Show the ellipsis in the middle
        return label
    }()

    private let statusLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        label.setContentHuggingPriority(.required, for: .horizontal)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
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

    private let textContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        return view
    }()

    /// Clear button; hidden by default
    lazy var clearButton: CustomButton = {
        let button = CustomButton()
        button.titleText = "multi_account_edit_accounts_clear".localized
        button.titleColor = .white
        button.titleFont = .pingFangRegular(ofSize: .bodySmall)
        button.backgroundColor = .error6
        button.layer.cornerRadius = 4
        button.isHidden = true
        button.addTarget(self, action: #selector(clearButtonAction), for: .touchUpInside)
        return button
    }()

    // MARK: - Setup UI
    override func setupSubviews() {
        contentView.addSubview(wrapperView)
        wrapperView.addSubview(containerView)
        containerView.addSubview(profileImageView)
        containerView.addSubview(textContainerView)
        containerView.addSubview(statusLabel)
        containerView.addSubview(clearButton)
        textContainerView.addSubview(nameLabel)
        textContainerView.addSubview(npubLabel)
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

        textContainerView.snp.makeConstraints { make in
            make.left.equalTo(profileImageView.snp.right).offset(6)
            make.right.equalTo(statusLabel.snp.left).offset(-8)
            make.top.equalTo(nameLabel.snp.top)
            make.bottom.equalTo(npubLabel.snp.bottom)
            make.centerY.equalToSuperview()
        }

        nameLabel.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.left.right.equalToSuperview()
        }

        npubLabel.snp.makeConstraints { make in
            make.top.equalTo(nameLabel.snp.bottom)
            make.left.right.equalToSuperview()
        }

        statusLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.right.equalToSuperview()
        }
        // The button width follows statusLabel
        clearButton.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalTo(statusLabel.snp.left)
            make.right.equalTo(statusLabel.snp.right)
        }
    }
}
