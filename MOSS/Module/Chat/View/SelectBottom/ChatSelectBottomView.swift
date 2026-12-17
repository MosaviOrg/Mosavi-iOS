//
//  ChatSelectBottomView.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import MossKit

protocol ChatSelectBottomViewDelegate: AnyObject {
    func didUnselectedMember(model: ChatSelectBottomItem)
    func didClickedDoneButton()
}

class ChatSelectBottomView: BaseView {

    static let height: CGFloat = 54.0

    weak var delegate: ChatSelectBottomViewDelegate?

    /// Action button style configuration; defaults to the existing "Done" button style.
    var actionTitle: String = "universal_done_button".localized {
        didSet {
            updateDoneButton()
        }
    }
    var enabledBackgroundColor: UIColor = .brand7 {
        didSet {
            updateDoneButton()
        }
    }
    var disabledBackgroundColor: UIColor = .textColorDisabled {
        didSet {
            updateDoneButton()
        }
    }
    var enabledTitleColor: UIColor = .white100 {
        didSet {
            updateDoneButton()
        }
    }
    var disabledTitleColor: UIColor = .white100 {
        didSet {
            updateDoneButton()
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .bgColorSecondarycontainer
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func addModel(model: ChatSelectBottomItem) {
        var models = selectedModels
        models.append(model)
        self.selectedModels = models
        let indexPath = IndexPath(item: selectedModels.count - 1, section: 0)
        collectionView.scrollToItem(at: indexPath, at: .right, animated: true)
    }

    public func removeModel(pubkey: String) {
        var models = selectedModels
        models.removeAll(where: { model in
            return model.bottomChatId == pubkey
        })
        self.selectedModels = models
    }

    public func removeModel(model: ChatSelectBottomItem) {
        var models = selectedModels
        models.removeAll(where: { _model in
            return model.bottomChatId == _model.bottomChatId
        })
        self.selectedModels = models
    }

    var alwaysEnableDone: Bool = false {
        didSet {
            updateDoneButton()
        }
    }
    var selectedModels: [ChatSelectBottomItem] = [] {
        didSet {
            collectionView.reloadData()
            updateDoneButton()
        }
    }

    private func updateDoneButton() {
        if selectedModels.count > 0 {
            doneButton.titleText = actionTitle + "(\(selectedModels.count))"
            doneButton.backgroundColor = enabledBackgroundColor
            doneButton.titleColor = enabledTitleColor
        } else {
            doneButton.titleText = actionTitle
            doneButton.backgroundColor = alwaysEnableDone ? enabledBackgroundColor : disabledBackgroundColor
            doneButton.titleColor = alwaysEnableDone ? enabledTitleColor : disabledTitleColor
        }
    }

    // MARK: UI

    private let itemHeight = 54.0
    private let itemWidth = 46.0
    private let avatarWH = 38.0
    private let lrOffset = 16.0
    private let cellIdentifier = ChatSelectBottomCell.cellIdentifier

    override func setupSubviews() {
        addSubview(collectionView)
        addSubview(doneButton)
    }

    override func buildConstraints() {
        collectionView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(lrOffset)
            make.centerY.equalToSuperview()
            make.height.equalTo(itemHeight)
            make.right.equalTo(doneButton.snp.left).offset(-32)
        }
        doneButton.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(lrOffset)
            make.centerY.equalToSuperview()
            if let titleLabel = doneButton.titleLabel {
                make.width.equalTo(titleLabel).inset(-8)
                make.height.equalTo(titleLabel).inset(-2)
            }
        }
    }

    lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        layout.itemSize = CGSize(width: avatarWH, height: avatarWH)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(ChatSelectBottomCell.self, forCellWithReuseIdentifier: cellIdentifier)
        return collectionView
    }()

    lazy var doneButton: CustomButton = {
        let button = CustomButton()
        button.layer.cornerRadius = 4.0
        button.layer.masksToBounds = true
        button.backgroundColor = disabledBackgroundColor
        button.titleColor = disabledTitleColor
        button.titleFont = .pingFangSemibold(ofSize: .markLarge)
        button.titleText = actionTitle
        button.addActionBlock { [weak self] _ in
            guard let self else { return }
            if selectedModels.count > 0 || alwaysEnableDone {
                delegate?.didClickedDoneButton()
            }
        }
        return button
    }()
}

extension ChatSelectBottomView: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return selectedModels.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellIdentifier, for: indexPath)
        if let bottomCell = cell as? ChatSelectBottomCell {
            bottomCell.item = selectedModels.value(of: indexPath.item)
            bottomCell.deleteAction = { [weak self] model in
                guard let self else { return }
                removeModel(model: model)
                delegate?.didUnselectedMember(model: model)
            }
        }

        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: itemWidth, height: itemHeight)
    }
}
