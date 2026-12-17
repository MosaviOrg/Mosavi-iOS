//
//  RelayDetailTextCell.swift
//  MOSS
//

import MossKit
import SnapKit
import UIKit

class RelayDetailTextCell: UITableViewCell {
    static let cellIdentifier = RelayDetailTextCell.self.description()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
        selectionStyle = .none
        setupSubviews()
        buildConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    var cellType: RelayDetailCellType = .relayUrl {
        didSet {
            titleLabel.text = cellType.cellTitle
        }
    }
    
    var cellText: String? = "" {
        didSet {
            contentLabel.text = cellText
            textView.text = cellText
            textView.sizeToFit()
        }
    }
    
    var hiddenSeparatorLine: Bool = false {
        didSet {
            separatorLine.isHidden = hiddenSeparatorLine
        }
    }
    
    // MARK: UI
    private func setupSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(contentLabel)
        contentView.addSubview(textView)
        contentView.addSubview(separatorLine)
    }
    
    private func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.horizontalEdges.equalToSuperview().inset(RelayDetailBaseUI.contentLROffset + 8)
        }
        textView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(4)
            make.horizontalEdges.equalToSuperview().inset(RelayDetailBaseUI.contentLROffset)
            make.bottom.equalToSuperview().inset(2)
        }
        contentLabel.snp.makeConstraints { make in
            make.edges.equalTo(textView).inset(8)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(RelayDetailBaseUI.contentLROffset)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }
    
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorDisabled
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        return label
    }()
    lazy var contentLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyLarge)
        label.textColor = .textColorPrimary
        label.isHidden = true
        label.numberOfLines = 0
        return label
    }()
    lazy var textView: UITextView = {
        let textView = UITextView()
        textView.backgroundColor = .clear
        textView.textContainerInset = .init(top: 8, left: 4, bottom: 8, right: 4)
        textView.font = .pingFangRegular(ofSize: .bodyLarge)
        textView.textColor = .textColorPrimary
        textView.isEditable = false
        textView.isScrollEnabled = false
        textView.kbMoving.enable = false
        return textView
    }()
    lazy var separatorLine: UIView = {
        let view = UIView()
        view.backgroundColor = .componentStroke
        return view
    }()
}
