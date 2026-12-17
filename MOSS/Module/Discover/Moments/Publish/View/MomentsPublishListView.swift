//
//  MomentsPublishListView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsPublishListView: BaseView {

    weak var delegate: MomentsPublishListViewDelegate?

    let viewModel: MomentsPublishViewModel
    init(viewModel: MomentsPublishViewModel) {
        self.viewModel = viewModel
        super.init(frame: .zero)
        enableDragDropReorder()
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func reloadData() {
        collectionView.reloadData()
    }

    func findImageCell(at index: Int) -> MomentsPublishImageCell? {
        guard let mediaSectionIndex else { return nil }
        let indexPath = IndexPath(item: index, section: mediaSectionIndex)
        return collectionView.cellForItem(at: indexPath) as? MomentsPublishImageCell
    }

    func findVideoCell() -> MomentsPublishVideoCell? {
        guard let mediaSectionIndex else { return nil }
        let indexPath = IndexPath(item: 0, section: mediaSectionIndex)
        return collectionView.cellForItem(at: indexPath) as? MomentsPublishVideoCell
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(collectionView)
        addSubview(trashView)
    }

    override func buildConstraints() {
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        trashView.snp.makeConstraints { make in
            make.left.bottom.right.equalToSuperview()
            make.height.equalTo(86.0)
        }
    }

    lazy var collectionView: MomentsPublishCollectionView = {
        var layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        let collectionView = MomentsPublishCollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.keyboardDismissMode = .onDrag
        collectionView.dataSource = self
        collectionView.delegate = self
        MomentsPublishCellType.allCases.forEach { cellType in
            collectionView.register(cellType.cellClass, forCellWithReuseIdentifier: cellType.cellIdentifier)
        }
        return collectionView
    }()

    lazy var trashView: MomentsPublishTrashView = {
        let view = MomentsPublishTrashView()
        view.isHidden = true
        view.addInteraction(UIDropInteraction(delegate: self))
        return view
    }()
}
