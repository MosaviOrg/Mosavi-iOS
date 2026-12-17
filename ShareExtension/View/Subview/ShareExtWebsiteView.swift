//
//  ShareExtWebsiteView.swift
//  MOSS
//

import MossKitExtension
import SnapKit
import UIKit

class ShareExtWebsiteView: UIView {
    var websiteURL: URL?
    var title: String?

    init(website: SharedWebsite?) {
        super.init(frame: .zero)
        self.websiteURL = website?.url
        self.title = website?.title
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupView() {
        backgroundColor = .systemBackground
        self.layer.cornerRadius = 4.0
        addSubview(textLabel)
        buildConstraints()
    }

    private func buildConstraints() {
        textLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().offset(8)
            make.trailing.equalToSuperview().inset(8)
        }
    }

    // MARK: Subview

    lazy var textLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangLight(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingTail

        // Show the title if there is one, otherwise show the URL
        var detailText = ""
        if let webtitle = title, webtitle.count > 0 {
            detailText = webtitle
        } else if let webURL = websiteURL {
            detailText = webURL.absoluteString
        }

        label.text = "[" + "se_single_chat_forward_link".localized + "] \(detailText)"
        return label
    }()
}
