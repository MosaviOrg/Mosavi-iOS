//
//  MineTabPubkeyCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class MineTabPubkeyCell: BaseTableViewCell {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
        setupSubviews()
        buildConstraints()
        updateUI()
   }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func updateUI() {
        titleLabel.text = "me_tab_my_pubkey".localized
    }

    override func setupSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(pubkeyView)
        contentView.addSubview(separatorLine)
    }
    
    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(MineTabBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
        }
        pubkeyView.snp.makeConstraints { make in
            make.left.equalTo(titleLabel.snp.right).offset(4)
            make.right.equalToSuperview().inset(MineTabBaseUI.contentLROffset)
            make.height.equalTo(MineTabBaseUI.imageWH)
            make.centerY.equalToSuperview()
        }
        separatorLine.snp.makeConstraints { make in
            make.left.equalTo(titleLabel)
            make.bottom.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }
    
    // MARK: Subviews
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .markLarge)
        label.textColor = .textColorSecondary
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()
    lazy var pubkeyView: KeyPairCopyView = {
        KeyPairCopyView(keyPair: AccountServiceInstance()?.keyPair, viewType: .public)
    }()
}

extension MineTabPubkeyCell: MineTabCellAction {
    func didSelectCell() {
        // do nothing
    }
}
