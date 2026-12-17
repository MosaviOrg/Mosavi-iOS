//
//  ChatMediaListViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit
import UIKit

final class ChatMediaListViewController: BaseViewController {
    let mediaHistoryLoader: ChatMediaHistoryLoader
    let initialMessageID: String?
    var sections: [ChatMediaListSection] = []

    init(
        chatID: String,
        chatType: ChatType,
        initialMessages: [MessageModel] = [],
        initialMessageID: String? = nil
    ) {
        self.mediaHistoryLoader = ChatMediaHistoryLoader(
            chatID: chatID,
            chatType: chatType,
            initialMessages: initialMessages,
            loadStrategy: .section
        )
        self.initialMessageID = initialMessageID
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .gray14
        loadInitialDataIfNeeded()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationBar.title = "chat_media_gallery_title".localized
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Layout is stable after the first positioning and after returning from Preview; when content is shorter than one screen, paging is started without relying on scrolling.
        loadMediaNearViewportIfNeeded()
    }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        let bottomInset = view.safeAreaInsets.bottom
        collectionView.contentInset.bottom = bottomInset
        collectionView.verticalScrollIndicatorInsets.bottom = bottomInset
    }

    // MARK: - Subviews

    override func setupSubviews() {
        view.addSubview(navigationBar)
        view.addSubview(collectionView)
        view.addSubview(emptyLabel)
    }

    override func buildConstaints() {
        navigationBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.height.equalTo(NAVI_BAR_HEIGHT)
        }
        collectionView.snp.makeConstraints { make in
            make.top.equalTo(navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview()
        }
        emptyLabel.snp.makeConstraints { make in
            make.center.equalTo(collectionView)
        }
    }

    // MARK: - Views

    lazy var navigationBar: NavigationBar = {
        let bar = NavigationBar()
        bar.backgroundColor = .gray14
        bar.title = "chat_media_gallery_title".localized
        bar.titleLabel.textColor = .white100
        bar.cancelButton.titleText = nil
        bar.cancelButton.image = .backBlack24.withTintColor(.white100)
        bar.cancelButton.addActionBlock { [weak self] _ in
            self?.dismiss()
        }
        bar.doneButton.isHidden = true
        bar.separatorLine.isHidden = false
        return bar
    }()

    lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 1.0
        layout.minimumInteritemSpacing = 1.0
        layout.sectionInset = .init(top: 0, left: 1.0, bottom: 0, right: 0)
        layout.headerReferenceSize = .init(width: SCREEN_WIDTH, height: 42.0)
        layout.sectionHeadersPinToVisibleBounds = true

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(
            ChatMediaListCell.self,
            forCellWithReuseIdentifier: ChatMediaListCell.cellIdentifier
        )
        collectionView.register(
            ChatMediaListHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: ChatMediaListHeaderView.reuseIdentifier
        )
        return collectionView
    }()

    lazy var emptyLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyLarge)
        label.textColor = .white80
        label.text = "chat_media_gallery_empty_state".localized
        label.isHidden = true
        return label
    }()
}

// MARK: - Navigation

extension ChatMediaListViewController {
    override var nx_translucentNavigationBar: Bool {
        return true
    }
}
