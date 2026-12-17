//
//  SettingsAccountHeader.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class SettingsAccountHeader: UITableViewHeaderFooterView {
    private struct HeaderUI {
        static let LRPadding = 24.0
        static let TBPadding = 8.0
        static let TitleHeight = 44.0
        static let CopyHeight = 44.0
    }
    
    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .clear
        setupSubviews()
        buildConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupSubviews() {
        contentView.addSubview(container)
        container.addSubview(titleLabel)
        container.addSubview(descLabel)
        container.addSubview(privKeyCopyView)
    }
    
    private func buildConstraints() {
        container.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalToSuperview().inset(HeaderUI.TBPadding)
        }
        titleLabel.snp.makeConstraints { make in
            make.height.equalTo(HeaderUI.TitleHeight)
            make.top.equalToSuperview().offset(HeaderUI.TBPadding)
            make.horizontalEdges.equalToSuperview().inset(HeaderUI.LRPadding)
        }
        descLabel.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(HeaderUI.LRPadding)
            make.top.equalTo(titleLabel.snp.bottom)
        }
        privKeyCopyView.snp.makeConstraints { make in
            make.height.equalTo(HeaderUI.CopyHeight)
            make.horizontalEdges.equalToSuperview().inset(HeaderUI.LRPadding)
            make.top.equalTo(descLabel.snp.bottom).offset(12)
            make.bottom.equalToSuperview().inset(HeaderUI.TBPadding)
        }
    }
    
    // MARK: Subview
    lazy var container: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        return view
    }()
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorDisabled
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        label.text = "sign_up_private_key_title".localized
        return label
    }()
    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorPrimary
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.text = "sign_up_private_key_description".localized
        label.numberOfLines = 0
        return label
    }()
    lazy var privKeyCopyView: KeyPairCopyView = {
        KeyPairCopyView(keyPair: AccountServiceInstance()?.keyPair, viewType: .private)
    }()
}
