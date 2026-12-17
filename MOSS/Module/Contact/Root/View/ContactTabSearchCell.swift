//
//  ContactTabSearchCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class ContactTabSearchCell: BaseTableViewCell {
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorPage
        setupSubviews()
        buildConstraints()
        updateUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: UI
    func updateUI() {
        guard var config = searchButton.configuration else { return }
        let attributes = AttributeContainer([
            .font: UIFont.pingFangSemibold(ofSize: .titleMedium),
            .foregroundColor: UIColor.textColorSelect])
        config.attributedTitle = AttributedString("universal_search".localized, attributes: attributes)
        searchButton.configuration = config
    }

    override func setupSubviews() {
        contentView.addSubview(searchButton)
    }
    
    override func buildConstraints() {
        searchButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ContactTabBaseUI.searchOffset)
            make.right.equalToSuperview().inset(ContactTabBaseUI.searchOffset)
            make.height.equalTo(ContactTabBaseUI.searchHeight)
            make.centerY.equalToSuperview()
        }
    }

    lazy var searchButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.image = .contactSearch24
        config.imagePadding = 4.0
        config.imagePlacement = .leading
        let button = UIButton(configuration: config)
        button.layer.cornerRadius = 4.0
        button.layer.masksToBounds = true
        button.backgroundColor = .bgColorContainer
        button.isUserInteractionEnabled = false
        return button
    }()
}
