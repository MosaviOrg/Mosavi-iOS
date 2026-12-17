//
//  ChannelMemberListSectionHeader.swift
//  MOSS
//

import MossKit
import SnapKit

final class ChannelMemberListSectionHeader: UITableViewHeaderFooterView {
    static let headerIdentifier = ChannelMemberListSectionHeader.self.description()

    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
        contentView.addSubview(markLabel)
        markLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ChatBaseUI.Member.contentLROffset)
            make.bottom.equalToSuperview()
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var mark: String = "" {
        didSet {
            markLabel.text = mark
        }
    }

    private lazy var markLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorPlaceholder
        return label
    }()
}
