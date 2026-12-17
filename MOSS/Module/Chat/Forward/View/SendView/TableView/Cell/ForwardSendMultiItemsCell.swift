//
//  ForwardSendMultiItemsCell.swift
//  MOSS
//

import MossClientUI
import SnapKit
import MossKit

class ForwardSendMultiItemsCell: BaseTableViewCell, ChatForwardSendCellProtocol {

    static let containerHeight: CGFloat = 44
    static let bottomPadding: CGFloat = 4
    static let cellHeight: CGFloat = containerHeight + bottomPadding

    func bind(sharedData: ForwardSharedData?) {
        guard let count = sharedData?.count else {
            return
        }
        titleLabel.text = "[\("se_multi_files_forward_text_one_by_one".localized)] \(count) \("se_multi_files_forward_suffix_one_by_one".localized)"
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(containerView)
        containerView.addSubview(titleLabel)
    }

    override func buildConstraints() {
        containerView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.left.right.equalToSuperview().inset(20)
            make.height.equalTo(Self.containerHeight)
        }
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(8)
            make.centerY.equalToSuperview()
        }
    }

    lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        view.layer.cornerRadius = 4.0
        view.layer.masksToBounds = true
        return view
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodyMedium)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        return label
    }()
}
