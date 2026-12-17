//
//  ChatDetailMemberCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import Foundation
import SnapKit

class ChatDetailMemberCell: BaseTableViewCell, ChatDetailCellProtocol {

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    weak var delegate: ChatDetailCellDelegate?

    var cellType: ChatDetailCellType?

    var groupEntity: GroupMetadataEntity?
    func updateGroup(groupEntity: GroupMetadataEntity?) {
        self.groupEntity = groupEntity
    }

    var selfMemberEntity: GroupMemberEntity?
    func updateSelfMember(memberEntity: GroupMemberEntity?) {
        selfMemberEntity = memberEntity
    }

    var memberPubkeyList: [String] = []

    func updateUI() {
        collectionView.reloadData()
    }

    override func setupSubviews() {
        contentView.addSubview(collectionView)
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
        collectionView.backgroundColor = .bgColorContainer
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.showsVerticalScrollIndicator = false
        GroupChatMemberListCellType.allCases.forEach { type in
            collectionView.register(type.cellClass, forCellWithReuseIdentifier: type.cellIdentifier)
        }

        return collectionView
    }()
}

extension ChatDetailMemberCell: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {

    var cellTypes: [GroupChatMemberListCellType] {
        var result: [GroupChatMemberListCellType] = Array(repeating: .user, count: memberPubkeyList.count)

        var fixedItems: [GroupChatMemberListCellType] = []
        if selfMemberEntity?.role == .member {
            if groupEntity?.requireReview == true {
                fixedItems.append(.share)
            } else {
                fixedItems.append(.add)
            }
        } else {
            fixedItems.append(contentsOf: [.add, .remove])
        }

        let userCellLimit = max(0, 20 - fixedItems.count)
        result = Array(result.prefix(userCellLimit))
        result.append(contentsOf: fixedItems)

        return result
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return cellTypes.count
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cellType = cellTypes[indexPath.row]
        return .init(width: cellType.cellWidth, height: cellType.cellHeight)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        let tbPadding = ChatBaseUI.Member.ListTBPadding
        let lrPadding = ChatBaseUI.Member.ListLRPadding + ChatBaseUI.Member.ListUserOffset
        return .init(top: tbPadding, left: lrPadding, bottom: tbPadding, right: lrPadding)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        let lrPadding = ChatBaseUI.Member.ListLRPadding + ChatBaseUI.Member.ListUserOffset
        let itemLRPadding = lrPadding * 2.0
        let totalItemWidth: CGFloat = ChatBaseUI.Member.ListUserWidth * 5
        let totalSpacingWidth = collectionView.width - totalItemWidth - itemLRPadding
        let spacing = totalSpacingWidth / 4
        return spacing
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return ChatBaseUI.Member.ListUserOffset
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cellType = cellTypes[indexPath.row]
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellType.cellIdentifier, for: indexPath)
        if let userCell = cell as? GroupChatMemberListUserCell {
            let userPubkey = memberPubkeyList.value(of: indexPath.row)
            userCell.update(groupId: groupEntity?.id, userPubkey: userPubkey)
        } else if let functionCell = cell as? GroupChatMemberListFunctionCell {
            functionCell.cellType = cellType
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let cell = collectionView.cellForItem(at: indexPath)
        if let functionCell = cell as? GroupChatMemberListFunctionCell {
            switch functionCell.cellType {
            case .add:
                delegate?.didTapAddMember()
            case .remove:
                delegate?.didTapRemoveMember()
            case .share:
                delegate?.groupMemberCellShareAction()
            default:
                break
            }
        } else if let userCell = cell as? GroupChatMemberListUserCell,
                  let pubkey = userCell.userPubkey {
            delegate?.didTapMember(pubkey: pubkey)
        }
    }
}
