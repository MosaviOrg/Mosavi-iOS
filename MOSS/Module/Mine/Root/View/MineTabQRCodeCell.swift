//
//  MineTabQRCodeCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class MineTabQRCodeCell: BaseTableViewCell {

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
        titleLabel.text = "me_tab_my_qr_code".localized
    }

    override func setupSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(qrcodeImageView)
    }
    
    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(MineTabBaseUI.contentLROffset)
            make.centerY.equalToSuperview()
        }
        qrcodeImageView.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(MineTabBaseUI.contentLROffset)
            make.width.height.equalTo(MineTabBaseUI.imageWH)
            make.centerY.equalToSuperview()
        }
    }

    // MARK: Subview
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .markLarge)
        label.textColor = .textColorSecondary
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()
    lazy var qrcodeImageView: UIImageView = {
        let imageView = UIImageView(image: .qrcode44)
        return imageView
    }()
}

extension MineTabQRCodeCell: MineTabCellAction {
    func didSelectCell() {
        guard let account = AccountServiceInstance()?.userAccount else { return }
        let qrcodeVC = MyQRCodeViewController(userAccount: account)
        self.navigationController()?.pushViewController(qrcodeVC, animated: true)
    }
}
