//
//  ChatMemberListSectionHeader.swift
//  MOSS
//

import Foundation
import SnapKit

class ChatMemberListSectionHeader: UITableViewHeaderFooterView {
    static let headerIdentifier = ChatMemberListSectionHeader.self.description()

    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
        setupSubviews()
        buildConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var mark: String = "" {
        didSet {
            markLabel.text = mark
        }
    }

    // MARK: UI
    private func setupSubviews() {
        contentView.addSubview(markLabel)
    }

    private func buildConstraints() {
        markLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ChatBaseUI.Member.contentLROffset)
            make.centerY.equalToSuperview()
        }
    }

    lazy var markLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorPlaceholder
        return label
    }()
}
