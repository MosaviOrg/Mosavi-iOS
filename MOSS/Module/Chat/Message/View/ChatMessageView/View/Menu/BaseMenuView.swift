//
//  BaseMenuView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class BaseMenuView: BaseView {

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .gray10
        layer.cornerRadius = 10.0
        layer.masksToBounds = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var didSelectedMenu: ((MessageMenuType) -> Void)?

    /// Will calculate item height and set MenuView size
    var data: [MessageMenuType] = [] {
        didSet {
            self.calculateItemHeight()
            self.size = .init(width: viewWidth, height: viewHeight)
        }
    }

    private var menuTextHeightMap: [MessageMenuType: CGFloat] = [:]
    private var itemHeight = MessageMenuBaseUI.itemMinHeight

    /// Must calculate height before reloadData
    private func calculateItemHeight() {
        itemHeight = MessageMenuBaseUI.itemMinHeight
        let width = MessageMenuBaseUI.itemWidth
        data.forEach { menuType in
            let textHeight = menuType.typeTitle.height(ofFont: MessageMenuBaseUI.menuFont, maxWidth: width)
            if textHeight > MessageMenuBaseUI.menuFont.lineHeight {
                itemHeight = MessageMenuBaseUI.itemMaxHeight
                menuTextHeightMap[menuType] = MessageMenuBaseUI.menuFont.lineHeight * 2.0
            } else {
                menuTextHeightMap[menuType] = MessageMenuBaseUI.menuFont.lineHeight
            }
        }
    }

    var viewWidth: CGFloat {
        let count = data.count
        var horizonCount = 0
        if count >= 5 {
            horizonCount = 5
        } else {
            horizonCount = count % 5
        }
        var width = MessageMenuBaseUI.collectionPadding * 2.0
        width += Double(horizonCount) * MessageMenuBaseUI.itemWidth
        width += Double((horizonCount - 1)) * MessageMenuBaseUI.itemPadding
        return width
    }

    var viewHeight: CGFloat {
        var height = MessageMenuBaseUI.collectionPadding * 2.0
        if data.count > 5 {
            height += itemHeight * 2.0
        } else {
            height += itemHeight
        }
        return height
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(collectionView)
    }

    override func buildConstraints() {
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.isPagingEnabled = true
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.showsVerticalScrollIndicator = false
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.scrollsToTop = false
        collectionView.register(MessageMenuCell.self, forCellWithReuseIdentifier: MessageMenuCell.cellIdentifier)
        return collectionView
    }()
}

extension BaseMenuView: UICollectionViewDelegate, UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return data.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let type = data[indexPath.row]
        let cellIdentifier = MessageMenuCell.cellIdentifier
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellIdentifier, for: indexPath)
        if let menuCell = cell as? MessageMenuCell {
            menuCell.type = type
            menuCell.textHeight = menuTextHeightMap[type] ?? 0.0
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let type = data[indexPath.row]
        didSelectedMenu?(type)
    }

    func collectionView(_ collectionView: UICollectionView, didHighlightItemAt indexPath: IndexPath) {
        let cell = collectionView.cellForItem(at: indexPath)
        cell?.contentView.backgroundColor = .black26
    }

    func collectionView(_ collectionView: UICollectionView, didUnhighlightItemAt indexPath: IndexPath) {
        let cell = collectionView.cellForItem(at: indexPath)
        cell?.contentView.backgroundColor = .clear
    }
}

extension BaseMenuView: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return .init(width: MessageMenuBaseUI.itemWidth,
                     height: itemHeight)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        let inset = MessageMenuBaseUI.collectionPadding
        return .init(top: inset, left: inset, bottom: inset, right: inset)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0.0
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return MessageMenuBaseUI.itemPadding
    }
}
