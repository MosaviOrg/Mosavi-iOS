//
//  ShareExtensionView.swift
//  MOSS
//

import Foundation
import MossKitExtension
import SnapKit
import UIKit

protocol ShareExtensionViewDelegate: AnyObject {
    func didClickClose()
    func didClickMenu()
}

class ShareExtensionView: UIView, ShareExtMenuItemViewDelegate {
    enum SubViewRenderType {
        case images
        case file
        case website
        case multiFiles
        case text
    }

    weak var delegate: ShareExtensionViewDelegate?

    let viewModel: ShareViewModel
    var media: [SharedMedia] {
        viewModel.media
    }
    var fileURLs: [URL] {
        viewModel.fileURLs
    }
    var website: SharedWebsite? {
        viewModel.website
    }
    var plainText: String? {
        viewModel.plainText
    }

    var closeShareView: (() -> Void)?
    var clickMenu: (() -> Void)?

    init(viewModel: ShareViewModel) {
        self.viewModel = viewModel
        let screenBounds = UIScreen.main.bounds
        let topOffset = 20.0
        let frame = CGRect(x: 0, y: topOffset, width: screenBounds.width, height: screenBounds.height - topOffset)
        super.init(frame: frame)
        setupView()
        buildConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private var subViewRenderType: SubViewRenderType? {
        if website != nil {
            return .website
        } else if fileURLs.count > 1 {
            // If there are multiple files, show the multi-file view
            return .multiFiles
        } else if fileURLs.count > 0, media.count > 0 {
            // If there are files and images, show the multi-file view
            return .multiFiles
        } else if media.count > 0 {
            return .images
        } else if fileURLs.count > 0 {
            return .file
        } else if plainText != nil {
            return .text
        }
        return nil
    }

    // Set up views
    private func setupView() {
        backgroundColor = .bgColorPage
        layer.cornerRadius = 12.0
        layer.masksToBounds = true

        addSubview(navBar)

        guard let renderType = subViewRenderType else {
            addSubview(emptyLabel)
            return
        }

        switch renderType {
        case .images:
            addSubview(imageView)
        case .file:
            addSubview(fileView)
        case .website:
            addSubview(websiteView)
        case .multiFiles:
            addSubview(multiFilesView)
        case .text:
            addSubview(textView)
        }

        addSubview(bottomLine)
        addSubview(menuItems)
        addSubview(footerLine)
        buildMenu()
    }

    private func buildMenu() {
        let menus: [ShareExtMenuItemView.MenuType] = [.sendToChat]
        for (index, menu) in menus.enumerated() {
            let isLast = index == menus.count - 1
            let menuItem = ShareExtMenuItemView(menu: menu, isLast: isLast)
            menuItem.delegate = self
            menuItems.addArrangedSubview(menuItem)
        }
    }

    // MARK: Action
    @objc private func closeButtonTapped() {
        delegate?.didClickClose()
    }

    @objc internal func menuDidTapped() {
        delegate?.didClickMenu()
    }

    // MARK: MenuItemViewDelegate
    func menuItemTapped(menu: ShareExtMenuItemView.MenuType) {
        switch menu {
        case .sendToChat:
            menuDidTapped()
        }
    }

    // MARK: Constraints
    private func buildConstraints() {
        constraintsNavBarArea()

        guard let renderType = subViewRenderType else {
            constraintsEmptyLabel()
            return
        }

        switch renderType {
        case .images:
            constraintsImageView()
            constraintsBottomArea(topView: imageView)
        case .file:
            constraintsFileView()
            constraintsBottomArea(topView: fileView)
        case .website:
            constraintsWebsiteView()
            constraintsBottomArea(topView: websiteView)
        case .multiFiles:
            constraintsMultiFilesView()
            constraintsBottomArea(topView: multiFilesView)
        case .text:
            constraintsTextView()
            constraintsBottomArea(topView: textView)
        }
    }

    private func constraintsEmptyLabel() {
        emptyLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.horizontalEdges.equalToSuperview().inset(20)
        }
    }

    private func constraintsImageView() {
        let height = ShareExtImageView.viewHeight(width: self.bounds.width, count: media.count)
        imageView.snp.makeConstraints { make in
            make.top.equalTo(navBar.snp.bottom).offset(20)
            make.centerX.equalToSuperview()
            make.width.equalToSuperview().inset(20)
            make.height.equalTo(height)
        }
    }

    private func constraintsFileView() {
        fileView.snp.makeConstraints { make in
            make.top.equalTo(navBar.snp.bottom).offset(20)
            make.centerX.equalToSuperview()
            make.width.equalTo(234)
            make.height.equalTo(76)
        }
    }

    private func constraintsWebsiteView() {
        websiteView.snp.makeConstraints { make in
            make.top.equalTo(navBar.snp.bottom).offset(20)
            make.centerX.equalToSuperview()
            make.width.equalToSuperview().inset(20)
            make.height.equalTo(44)
        }
    }

    private func constraintsMultiFilesView() {
        multiFilesView.snp.makeConstraints { make in
            make.top.equalTo(navBar.snp.bottom).offset(20)
            make.centerX.equalToSuperview()
            make.width.equalToSuperview().inset(20)
            make.height.equalTo(44)
        }
    }

    private func constraintsTextView() {
        textView.snp.makeConstraints { make in
            make.top.equalTo(navBar.snp.bottom).offset(20)
            make.centerX.equalToSuperview()
            make.width.equalToSuperview().inset(20)
            make.height.equalTo(52)
        }
    }

    private func constraintsNavBarArea() {
        navBar.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.width.equalToSuperview()
            make.height.equalTo(44)
        }
    }

    private func constraintsBottomArea(topView: UIView) {
        bottomLine.snp.makeConstraints { make in
            make.top.equalTo(topView.snp.bottom).offset(20)
            make.width.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }

        menuItems.snp.makeConstraints { make in
            make.top.equalTo(bottomLine.snp.bottom)
            make.height.equalTo(54)
            make.width.equalToSuperview()
        }

        footerLine.snp.makeConstraints { make in
            make.top.equalTo(menuItems.snp.bottom)
            make.width.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    // MARK: Subview

    lazy var navBar: ShareExtNavBar = {
        let navBar = ShareExtNavBar()
        navBar.closeButton.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        return navBar
    }()

    lazy var bottomLine: UIView = {
        return buildLine()
    }()

    lazy var footerLine: UIView = {
        return buildLine()
    }()

    private func buildLine() -> UIView {
        let lineView = UIView()
        lineView.backgroundColor = .componentStroke
        return lineView
    }

    lazy var emptyLabel: UILabel = {
        let label = UILabel()
        label.text = "se_plain_text_not_supported".localized
        label.textColor = .textColorSecondary
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    lazy var imageView: ShareExtImageView = {
        let imageView = ShareExtImageView(media: media)
        return imageView
    }()

    lazy var fileView: ShareExtFileView = {
        let fileView = ShareExtFileView(url: fileURLs[0])
        return fileView
    }()

    lazy var websiteView: ShareExtWebsiteView = {
        let view = ShareExtWebsiteView(website: website)
        return view
    }()

    lazy var menuItems: UIStackView = {
        let menuItem = UIStackView()
        menuItem.axis = .vertical
        menuItem.spacing = 10
        menuItem.translatesAutoresizingMaskIntoConstraints = false
        return menuItem
    }()

    lazy var multiFilesView: ShareExtMultiFilesView = {
        let view = ShareExtMultiFilesView(count: fileURLs.count + media.count)
        return view
    }()

    lazy var textView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        view.layer.cornerRadius = 4
        view.layer.masksToBounds = true
        view.addSubview(textLabel)
        textLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(8)
            make.right.equalToSuperview().offset(-8)
            make.centerY.equalToSuperview()
        }
        return view
    }()

    lazy var textLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangLight(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingTail
        label.text = plainText
        return label
    }()
}
