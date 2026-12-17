//
//  ChatMorePanel+CollectionView.swift
//  MOSS
//

import Foundation

extension ChatMorePanel: UICollectionViewDelegate, UICollectionViewDataSource {
    var pageItemCount: Int {
        return 8
    }

    func items(of section: Int) -> [ChatMorePanelActionType] {
        let itemsArray = items.chunked(into: pageItemCount)
        return itemsArray[section]
    }

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        let itemsArray = items.chunked(into: pageItemCount)
        return itemsArray.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return pageItemCount
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let type = typeOfIndexPath(indexPath: indexPath)
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ChatMorePanelCell.cellIdentifier,
                                                      for: indexPath)
        if let panelCell = cell as? ChatMorePanelCell {
            panelCell.type = type
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if let type = typeOfIndexPath(indexPath: indexPath) {
            didSelectedAction?(type)
        }
    }

    /// transform indexPath.row to items type
    private func typeOfIndexPath(indexPath: IndexPath) -> ChatMorePanelActionType? {
        let sectionItems = items(of: indexPath.section)
        let row = indexPath.row
        if row % 2 == 0 {
            // top four item
            return sectionItems.value(of: row / 2)
        } else {
            // bottom four item
            return sectionItems.value(of: (pageItemCount + row) / 2)
        }
    }
}

extension ChatMorePanel: UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = ChatMessageBaseUI.Panel.moreCellWidth
        let height = ChatMessageBaseUI.Panel.moreCollectionHeight / 2.0 - ChatMessageBaseUI.Panel.moreCellTBPadding * 2.0
        return .init(width: width, height: height)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        let cellWidth = ChatMessageBaseUI.Panel.moreCellWidth
        let spacing = collectionView.width - cellWidth * Double(pageItemCount) / 2
        let lrPadding = spacing / Double((pageItemCount / 2 + 1))
        let tbPadding = ChatMessageBaseUI.Panel.moreCellTBPadding
        return .init(top: tbPadding, left: lrPadding, bottom: tbPadding, right: lrPadding)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        let cellWidth = ChatMessageBaseUI.Panel.moreCellWidth
        let spacing = collectionView.width - cellWidth * Double(pageItemCount) / 2
        return spacing / Double((pageItemCount / 2 + 1))
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0.0
    }
}
