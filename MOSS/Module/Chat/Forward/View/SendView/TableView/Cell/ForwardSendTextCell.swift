//
//  ForwardSendTextCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class ForwardSendTextCell: BaseTableViewCell, ChatForwardSendCellProtocol {

    static let containerHeight: CGFloat = 44
    static let containerMaxHeight: CGFloat = 52
    static let bottomPadding: CGFloat = 4
    static let font = UIFont.pingFangLight(ofSize: .bodyMedium)
    static let lrPadding: CGFloat = 20
    static let titleLRPadding: CGFloat = 8

    static func cellHeight(sharedData: ForwardSharedData?) -> CGFloat {
        guard case let .text(text) = sharedData?.firstItem else {
            return containerHeight + bottomPadding
        }
        let maxWidth = SCREEN_WIDTH - (lrPadding * 2) - (titleLRPadding * 2)
        let height = text.height(ofFont: font, maxWidth: maxWidth)
        if height < ceil(font.lineHeight + 2.0) {
            return containerHeight + bottomPadding
        } else {
            return containerMaxHeight + bottomPadding
        }
    }

    func bind(sharedData: ForwardSharedData?) {
        if case let .text(text) = sharedData?.firstItem {
            titleLabel.text = text
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(containerView)
        containerView.addSubview(titleLabel)
    }

    override func buildConstraints() {
        containerView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(Self.lrPadding)
            make.right.equalToSuperview().offset(-Self.lrPadding)
            make.top.equalToSuperview()
            make.bottom.equalToSuperview().offset(-Self.bottomPadding)
        }
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(Self.titleLRPadding)
            make.right.equalToSuperview().offset(-Self.titleLRPadding)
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
