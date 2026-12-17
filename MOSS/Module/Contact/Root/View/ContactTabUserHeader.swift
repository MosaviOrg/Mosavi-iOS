//
//  ContactTabUserHeader.swift
//  MOSS
//

import UIKit
import SnapKit

class ContactTabUserHeader: UITableViewHeaderFooterView {

    static let headerIdentifier = ContactTabUserHeader.self.description()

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
            make.left.equalToSuperview().offset(ContactTabBaseUI.contentLeftOffset)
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
