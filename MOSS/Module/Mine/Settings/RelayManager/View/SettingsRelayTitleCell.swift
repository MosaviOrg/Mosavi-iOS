//
//  SettingsRelayTitleCell.swift
//  MOSS
//

import UIKit
import SnapKit

class SettingsRelayTitleCell: UITableViewCell {
    static let cellIdentifier = SettingsRelayTitleCell.self.description()
    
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
    
    var usingState = SettingsRelayInfo.RelayUsingState.using {
        didSet {
            switch usingState {
            case .using:
                titleLabel.text = "relays_connected_relay_title".localized
            case .unused:
                titleLabel.text = "relays_recommended_relay_title".localized
            }
        }
    }
    
    // MARK: UI
    private func setupSubviews() {
        contentView.addSubview(titleLabel)
    }

    private func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(24)
            make.centerY.equalToSuperview()
        }
    }
    
    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorDisabled
        label.font = .pingFangSemibold(ofSize: .titleSmall)
        return label
    }()
}
