//
//  NewFriendsTimeHeaderView.swift
//  MOSS
//

import UIKit
import SnapKit

class NewFriendsTimeHeaderView: UITableViewHeaderFooterView {

    static let headerIdentifier = NewFriendsTimeHeaderView.self.description()
    
    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
        setupSubviews()
        buildConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    var headerType: NewFriendsHeaderType = .recent {
        didSet {
            timeLabel.text = headerType.headerTitle
        }
    }
    
    // MARK: UI
    private func setupSubviews() {
        contentView.addSubview(timeLabel)
    }
    
    private func buildConstraints() {
        timeLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalToSuperview().offset(NewFriendsBaseUI.timeLROffset)
        }
    }
    
    lazy var timeLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.textColor = .textColorPlaceholder
        return label
    }()
}
