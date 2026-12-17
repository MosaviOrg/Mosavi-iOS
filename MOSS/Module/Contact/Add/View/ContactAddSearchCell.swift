//
//  ContactAddSearchCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class ContactAddSearchCell: BaseTableViewCell {
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorPage
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc private func searchButtonAction() {
        SearchServiceInstance()?.pushPubkeySearchPage()
    }
    
    // MARK: UI
    override func setupSubviews() {
        contentView.addSubview(searchButton)
    }
    
    override func buildConstraints() {
        searchButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ContactAddBaseUI.searchLROffset)
            make.right.equalToSuperview().inset(ContactAddBaseUI.searchLROffset)
            make.height.equalTo(ContactAddBaseUI.searchHeight)
            make.centerY.equalToSuperview()
        }
    }
    
    lazy var searchButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.image = .contactSearch24
        config.imagePadding = 4.0
        config.imagePlacement = .leading
        let attributes = AttributeContainer([
            .font: UIFont.pingFangSemibold(ofSize: .titleMedium),
            .foregroundColor: UIColor.textColorSelect])
        config.attributedTitle = AttributedString("contacts_search_bar_desc".localized, attributes: attributes)
        let button = UIButton(configuration: config)
        button.layer.cornerRadius = 4.0
        button.layer.masksToBounds = true
        button.backgroundColor = .bgColorContainer
        button.addTarget(self, action: #selector(searchButtonAction), for: .touchUpInside)
        return button
    }()
}
