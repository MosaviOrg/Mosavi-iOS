//
//  MomentsPublishListView+Data.swift
//  MOSS
//

import MossKit

extension MomentsPublishListView: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UICollectionViewDelegate {

    var contentLRPadding: CGFloat { 32.0 }
    var itemOffset: CGFloat { 6.0 }

    var sectionTypes: [[MomentsPublishCellType]] {
        var types = [[MomentsPublishCellType.input]]
        if viewModel.videoAsset != nil {
            types.append([.video, .block])
            return types
        }
        var imageTypes = Array(repeating: MomentsPublishCellType.image, count: viewModel.imageAssets.count)
        if viewModel.showAddCell {
            imageTypes.append(.add)
        }
        types.append(contentsOf: [imageTypes])
        return types
    }

    /// The section index that contains media (images grid or single video)
    var mediaSectionIndex: Int? {
        // section 0 = input; section 1 = media (images or video) when present
        guard sectionTypes.count > 1 else { return nil }
        return 1
    }

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return sectionTypes.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        let cellTypes = sectionTypes[section]
        return cellTypes.count
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        switch section {
        case 0:
            return .init(top: 0, left: contentLRPadding, bottom: 0, right: contentLRPadding)
        case 1:
            return .init(top: 0, left: contentLRPadding, bottom: 0, right: contentLRPadding)
        default:
            return .zero
        }
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        switch section {
        case 1:
            return itemOffset
        default:
            return 0.0
        }
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        switch section {
        case 1:
            return itemOffset
        default:
            return 0.0
        }
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cellTypes = sectionTypes[indexPath.section]
        let type = cellTypes[indexPath.item]
        switch type {
        case .input:
            let width = collectionView.width - contentLRPadding * 2
            let height = MomentsPublishInputCell.calculateCellHeight(cellWidth: width, text: viewModel.inputText)
            return CGSize(width: width, height: height)
        case .video:
            if let media = viewModel.videoAsset {
                let size = MomentsPublishVideoCell.calculateCellSize(videoSize: media.size)
                return size
            }
            return CGSize(width: MomentsPublishVideoCell.maxWH, height: MomentsPublishVideoCell.minWH)
        case .block:
            let width = collectionView.width - contentLRPadding * 2
            if let media = viewModel.videoAsset {
                let size = MomentsPublishVideoCell.calculateCellSize(videoSize: media.size)
                let cellWidth = width - size.width - itemOffset
                return CGSize(width: cellWidth, height: size.height)
            }
            return .zero
        case .image, .add:
            let width = floor((collectionView.width - contentLRPadding * 2 - itemOffset * 2) / 3.0)
            return CGSize(width: width, height: width)
        }
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cellTypes = sectionTypes[indexPath.section]
        let type = cellTypes[indexPath.item]
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: type.cellIdentifier, for: indexPath)
        if let inputCell = cell as? MomentsPublishInputCell {
            inputCell.inputTextView.text = viewModel.inputText
            inputCell.inputTextDidChange = { [weak self] text in
                guard let self else { return }
                self.viewModel.updateInputText(text)
                self.collectionView.reconfigureItems(at: [indexPath])
            }
        }
        if let imageCell = cell as? MomentsPublishImageCell {
            let media = viewModel.imageAssets[indexPath.item]
            imageCell.imageAsset = media.asset
        }
        if let videoCell = cell as? MomentsPublishVideoCell {
            videoCell.videoAsset = viewModel.videoAsset?.asset
            videoCell.videoSize = viewModel.videoAsset?.size
        }
        if let addCell = cell as? MomentsPublishAddCell {
            self.collectionView.addCell = addCell
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let cellTypes = sectionTypes[indexPath.section]
        let type = cellTypes[indexPath.item]
        switch type {
        case .image:
            delegate?.publishListViewDidSelectedMedia(index: indexPath.item)
        case .video:
            delegate?.publishListViewDidSelectedMedia(index: 0)
        case .add:
            delegate?.publishListViewDidSelectedAdd()
        default:
            break
        }
    }
}
