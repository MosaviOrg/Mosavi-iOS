//
//  MomentsPublishCollectionView.swift
//  MOSS
//

import MossKit

class MomentsPublishCollectionView: UICollectionView {

    override init(frame: CGRect, collectionViewLayout layout: UICollectionViewLayout) {
        super.init(frame: frame, collectionViewLayout: layout)
        addSubview(addButton)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    weak var addCell: MomentsPublishAddCell?

    func updateAddButton(hide: Bool) {
        guard let addCell else {
            return
        }
        addCell.isHidden = !hide
        addButton.frame = addCell.frame
        addButton.isHidden = hide
    }

    lazy var addButton: CustomButton = {
        let button = CustomButton()
        button.backgroundColor = .bgColorSecondarycontainer
        button.image = .momentsPublishAdd
        button.isHidden = true
        return button
    }()
}
