//
//  ChatMorePanel.swift
//  MOSS
//

import Foundation
import SnapKit
import MossKit

class ChatMorePanel: ChatBasePanel {
    typealias PanelSelectActionBlock = (ChatMorePanelActionType) -> Void
    var didSelectedAction: PanelSelectActionBlock?

    override var panelHeight: CGFloat {
        return ChatMessageBaseUI.Panel.morePanelHeight + SAFE_AREA_INSETS.bottom
    }

    var items: [ChatMorePanelActionType] {
        var _item: [ChatMorePanelActionType] = [.album, .camera]
        switch chatType {
        case .dm:
            if chatId != AccountServiceInstance()?.loginPubkey {
                _item.append(contentsOf: [.voiceCall, .videoCall])
            }
        case .group:
            _item.append(.groupCall)
        case .team, .channel:
            break
        }
        
        // Add the send file button.
        _item.append(contentsOf: [.contactCard, .file])

        return _item
    }

    // MARK: Action
    @objc private func pageControlChanged(_ sender: UIPageControl) {

    }

    // MARK: UI
    override func setupSubviews() {
        addSubview(collectionView)
        addSubview(pageControl)
        addSubview(separatorLine)
    }

    override func buildConstraints() {
        collectionView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(ChatMessageBaseUI.Panel.topPadding)
            make.height.equalTo(ChatMessageBaseUI.Panel.moreCollectionHeight)
        }
        pageControl.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(collectionView.snp.bottom)
            make.height.equalTo(20)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.isPagingEnabled = true
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.showsVerticalScrollIndicator = false
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.scrollsToTop = false
        collectionView.register(ChatMorePanelCell.self,
                                forCellWithReuseIdentifier: ChatMorePanelCell.cellIdentifier)
        return collectionView
    }()

    lazy var pageControl: UIPageControl = {
        let pageControl = UIPageControl()
        pageControl.pageIndicatorTintColor = UIColor.gray
        pageControl.currentPageIndicatorTintColor = UIColor.darkGray
        pageControl.addTarget(self, action: #selector(pageControlChanged(_:)), for: .valueChanged)
        return pageControl
    }()

    lazy var separatorLine: UIView = {
        let line = UIView()
        line.backgroundColor = .componentStroke
        return line
    }()
}
