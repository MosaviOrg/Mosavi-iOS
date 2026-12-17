//
//  ChannelMemberSearchEntryView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

/// Shared search entry for channel member pages (reused by list and selection pages)
final class ChannelMemberSearchEntryView: BaseView {
    var tapAction: (() -> Void)?

    override func setupSubviews() {
        addSubview(searchButton)
    }

    override func buildConstraints() {
        searchButton.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        backgroundView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(ChatBaseUI.Member.searchOffset)
            make.right.equalToSuperview().inset(ChatBaseUI.Member.searchOffset)
            make.height.equalTo(ChatBaseUI.Member.searchHeight)
            make.centerY.equalToSuperview()
        }
    }

    @objc
    private func searchButtonAction() {
        tapAction?()
    }

    private lazy var searchButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.image = .contactSearch24
        config.imagePadding = 4.0
        config.imagePlacement = .leading
        let attributes = AttributeContainer([
            .font: UIFont.pingFangSemibold(ofSize: .titleMedium),
            .foregroundColor: UIColor.textColorSelect
        ])
        config.attributedTitle = AttributedString("universal_search".localized, attributes: attributes)
        let button = UIButton(configuration: config)
        button.backgroundColor = .bgColorPage
        button.addTarget(self, action: #selector(searchButtonAction), for: .touchUpInside)
        button.insertSubview(backgroundView, at: 0)
        return button
    }()

    private lazy var backgroundView: UIView = {
        let view = UIView()
        view.isUserInteractionEnabled = false
        view.backgroundColor = .bgColorContainer
        view.layer.cornerRadius = 4.0
        view.layer.masksToBounds = true
        return view
    }()
}
