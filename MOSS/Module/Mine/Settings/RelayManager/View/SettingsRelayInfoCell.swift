//
//  SettingsRelayInfoCell.swift
//  MOSS
//

import UIKit
import SnapKit
import MossKit

class SettingsRelayInfoCell: UITableViewCell {
    static let cellIdentifier = SettingsRelayInfoCell.self.description()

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

    var relayInfo: SettingsRelayInfo? {
        didSet {
            if let relayInfo {
                urlLabel.text = relayInfo.relayURL.absoluteString
                speedLabel.text = relayInfo.speed != nil ? "\(relayInfo.speed!)ms" : nil
                switch relayInfo.usingState {
                case .using:
                    leftIcon.image = .settingsRelayDisable
                case .unused:
                    leftIcon.image = .settingsRelayEnable
                }
                switch relayInfo.connectState {
                case .notConnected, .connecting, .attemptReconnecting:
                    rightIcon.image = .settingsRelayTesting
                case .connected:
                    rightIcon.image = .settingsRelayConnect
                case .error, .unavailable:
                    rightIcon.image = .settingsRelayDisconnect
                }
            }
        }
    }
    typealias UsingStateActionBlock = ((SettingsRelayInfo) -> Void)
    var usingStateActionBlock: UsingStateActionBlock?

    // MARK: Action
    @objc private func leftIconAction() {
        guard let relayInfo else {
            return
        }
        usingStateActionBlock?(relayInfo)
    }

    // MARK: UI
    private func setupSubviews() {
        contentView.addSubview(bgView)
        bgView.addSubview(leftIcon)
        bgView.addSubview(urlLabel)
        bgView.addSubview(speedLabel)
        bgView.addSubview(rightIcon)
    }

    private func buildConstraints() {
        bgView.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(SettingsRelayBaseUI.LRPadding)
            make.top.bottom.equalToSuperview()
        }
        leftIcon.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(8)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(SettingsRelayBaseUI.IconWH)
        }
        rightIcon.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(8)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(SettingsRelayBaseUI.IconWH)
        }
        urlLabel.snp.makeConstraints { make in
            make.left.equalTo(leftIcon.snp.right).offset(8)
            make.centerY.equalToSuperview()
        }
        speedLabel.snp.makeConstraints { make in
            make.left.equalTo(urlLabel.snp.right).offset(8).priority(.low)
            make.right.equalTo(rightIcon.snp.left).offset(-8)
            make.centerY.equalToSuperview()
        }
    }

    // MARK: Subview
    private lazy var bgView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorBrandLight
        return view
    }()
    private lazy var leftIcon: CustomButton = {
        let button = CustomButton()
        button.addTarget(self, action: #selector(leftIconAction), for: .touchUpInside)
        return button
    }()
    private lazy var urlLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorPrimary
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        return label
    }()
    private lazy var speedLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorPrimary
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textAlignment = .right
        return label
    }()
    private lazy var rightIcon: UIImageView = {
        return UIImageView()
    }()
}

class SettingsRelayInfoSeparatorCell: UITableViewCell {
    static let cellIdentifier = SettingsRelayInfoSeparatorCell.self.description()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
        selectionStyle = .none
        contentView.addSubview(bgView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var cellType: SettingsRelayCellType = .infoSeparator {
        didSet {
            updateRoundCorner()
        }
    }

    // MARK: UI
    private func updateRoundCorner() {
        if cellType == .infoSeparator {
            bgView.layer.cornerRadius = 0
            bgView.layer.maskedCorners = []
            return
        }
        var corners: UIRectCorner = []
        if cellType == .infoHeader {
            corners.insert(.topLeft)
            corners.insert(.topRight)
        } else if cellType == .infoFooter {
            corners.insert(.bottomLeft)
            corners.insert(.bottomRight)
        }
        bgView.roundCorners(corners: corners, radius: 6.0)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        bgView.width = contentView.width - SettingsRelayBaseUI.LRPadding * 2.0
        bgView.height = contentView.height
        bgView.left = SettingsRelayBaseUI.LRPadding
        updateRoundCorner()
    }

    private lazy var bgView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorBrandLight
        return view
    }()
}
