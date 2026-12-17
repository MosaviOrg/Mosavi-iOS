//
//  ForwardSendLinkCell.swift
//  MOSS
//

import MossClientUI
import SnapKit
import MossKit

class ForwardSendLinkCell: BaseTableViewCell, ChatForwardSendCellProtocol {

    static let containerHeight: CGFloat = 44
    static let bottomPadding: CGFloat = 4
    static let cellHeight: CGFloat = containerHeight + bottomPadding

    func bind(sharedData: ForwardSharedData?) {
        guard case let .url(url) = sharedData?.firstItem else {
            return
        }
        titleLabel.text = "[\("se_single_chat_forward_link".localized)] \(url)"
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(containerView)
        containerView.addSubview(titleLabel)
    }

    override func buildConstraints() {
        containerView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(20)
            make.right.equalToSuperview().offset(-20)
            make.top.equalToSuperview()
            make.bottom.equalToSuperview().offset(-Self.bottomPadding)
        }
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(8)
            make.right.equalToSuperview().offset(-8)
        }
    }

    lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        view.layer.cornerRadius = 4
        view.layer.masksToBounds = true
        return view
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangLight(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingTail
        return label
    }()
}
