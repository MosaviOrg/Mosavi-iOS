//
//  MomentsDetailLikesCollectionView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import SDWebImage

class MomentsDetailLikesCollectionView: BaseView {

    var likesModel: MomentsPostLikesModel?
    var count: Int {
        likesModel?.likesCount ?? 0
    }

    func update(likesModel: MomentsPostLikesModel?) {
        self.likesModel = likesModel
        updateUI()
    }

    func updateUI() {
        collectionView.reloadData()
    }

    override func setupSubviews() {
        backgroundColor = .bgColorBottomBackground
        addSubview(likeIconView)
        addSubview(collectionView)
    }

    override func buildConstraints() {
        let padding = MomentsPostBaseUI.Likes.contentPadding
        likeIconView.snp.makeConstraints { make in
            make.width.height.equalTo(MomentsPostBaseUI.Likes.likesIconSize)
            make.left.equalToSuperview().offset(padding)
            make.top.equalToSuperview().offset(16)
        }
        collectionView.snp.makeConstraints { make in
            make.left.equalTo(likeIconView.snp.right).offset(padding)
            make.right.equalToSuperview().inset(padding)
            make.top.equalToSuperview().offset(padding)
            make.bottom.equalToSuperview().inset(padding)
        }
    }

    lazy var likeIconView: UIImageView = {
        return .init(image: .momentsLikeIconBlue)
    }()

    lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = MomentsPostBaseUI.Likes.avatarSpacing
        layout.minimumInteritemSpacing = 0
        layout.sectionInset = .zero
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.showsVerticalScrollIndicator = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(MomentsDetailLikeAvatarCell.self, forCellWithReuseIdentifier: MomentsDetailLikeAvatarCell.cellIdentifier)
        collectionView.register(MomentsDetailLikeMoreCell.self, forCellWithReuseIdentifier: MomentsDetailLikeMoreCell.cellIdentifier)
        return collectionView
    }()
}

extension MomentsDetailLikesCollectionView: UICollectionViewDelegateFlowLayout, UICollectionViewDataSource, UICollectionViewDelegate {

    var avatarCount: Int {
        return likesModel?.avatarList.count ?? 0
    }

    var needShowMore: Bool {
        return count > avatarCount
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if needShowMore {
            return avatarCount + 1
        }
        return avatarCount
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if indexPath.item == avatarCount && needShowMore {
            return MomentsDetailLikeMoreCell.cellSize
        }
        return MomentsDetailLikeAvatarCell.cellSize
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.item == avatarCount && needShowMore {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: MomentsDetailLikeMoreCell.cellIdentifier, for: indexPath)
            if let moreCell = cell as? MomentsDetailLikeMoreCell {
                moreCell.updateUI(count: count - avatarCount)
            }
            return cell
        }
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: MomentsDetailLikeAvatarCell.cellIdentifier, for: indexPath)
        if let avatarCell = cell as? MomentsDetailLikeAvatarCell,
           let avatarUrl = likesModel?.avatarList.value(of: indexPath.row) {
            avatarCell.updateUI(avatarUrl: avatarUrl)
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.item == avatarCount && needShowMore {
            return
        }
        let likeEntity = likesModel?.likesList.value(of: indexPath.item)
        if let pubkey = likeEntity?.authorPubkey {
            ContactServiceInstance()?.pushContactProfile(with: pubkey)
        }
    }
}
