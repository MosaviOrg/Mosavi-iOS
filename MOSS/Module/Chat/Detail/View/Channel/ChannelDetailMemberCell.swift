//
//  ChannelDetailMemberCell.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

class ChannelDetailMemberCell: BaseTableViewCell, ChatDetailCellProtocol {
    static let maxDisplayCount = 5
    static let titleHeight: CGFloat = 54.0
    static let memberTopPadding: CGFloat = 0.0
    static let memberBottomPadding: CGFloat = 15.0
    static let memberItemHeight: CGFloat = 66.0
    static let memberLineSpacing: CGFloat = 20.0

    static func cellHeight(memberCount: Int, selfRole: ChannelMemberRole?) -> CGFloat {
        let functionCount: Int
        switch selfRole {
        case .owner, .admin:
            functionCount = 2
        case .member:
            functionCount = 1
        case .none:
            functionCount = 0
        }
        let userDisplayCount = min(memberCount, max(0, maxDisplayCount - functionCount))
        let totalCellCount = userDisplayCount + functionCount
        let rowCount: CGFloat = totalCellCount > 0 ? 1 : 0
        let memberAreaHeight = memberTopPadding
        + (rowCount * memberItemHeight)
        + (max(rowCount - 1, 0) * memberLineSpacing)
        + memberBottomPadding
        return titleHeight + memberAreaHeight
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.backgroundColor = .bgColorContainer
        selectionStyle = .default
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    weak var delegate: ChatDetailCellDelegate?
    var cellType: ChatDetailCellType?

    var channelEntity: ChannelMetadataEntity?
    func updateChannel(channelEntity: ChannelMetadataEntity?) {
        self.channelEntity = channelEntity
    }

    var selfChannelMemberEntity: ChannelMemberEntity?
    func updateSelfChannelMember(memberEntity: ChannelMemberEntity?) {
        selfChannelMemberEntity = memberEntity
    }

    var memberPubkeyList: [String] = []

    func updateUI() {
        collectionView.reloadData()
    }

    override func setupSubviews() {
        contentView.addSubview(titleLabel)
        contentView.addSubview(arrowImageView)
        contentView.addSubview(collectionView)
    }

    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.left.equalTo(16.0)
            make.top.equalToSuperview()
            make.height.equalTo(Self.titleHeight)
            make.right.lessThanOrEqualTo(arrowImageView.snp.left).offset(-8.0)
        }
        arrowImageView.snp.makeConstraints { make in
            make.centerY.equalTo(titleLabel)
            make.right.equalTo(-16.0)
            make.width.height.equalTo(ChatDetailBaseUI.Content.arrowWH)
        }
        collectionView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(28.0)
            make.top.equalTo(titleLabel.snp.bottom).offset(Self.memberTopPadding)
            make.bottom.equalToSuperview().offset(-Self.memberBottomPadding)
        }
    }

    private var cellTypes: [ChannelDetailMemberItemType] {
        let functionCellTypes: [ChannelDetailMemberItemType]
        switch selfChannelMemberEntity?.role {
        case .owner, .admin:
            functionCellTypes = [.add, .remove]
        case .member:
            functionCellTypes = [.add]
        case .none:
            functionCellTypes = []
        }
        let userLimit = max(0, Self.maxDisplayCount - functionCellTypes.count)
        var result = Array(repeating: ChannelDetailMemberItemType.user, count: min(memberPubkeyList.count, userLimit))
        result.append(contentsOf: functionCellTypes)
        return result
    }

    lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .bgColorContainer
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.showsVerticalScrollIndicator = false
        collectionView.isScrollEnabled = false
        ChannelDetailMemberItemType.allCases.forEach { type in
            collectionView.register(type.cellClass, forCellWithReuseIdentifier: type.cellIdentifier)
        }

        return collectionView
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "channel_profile_member_avatars_label".localized
        label.textColor = .textColorPrimary
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        return label
    }()

    lazy var arrowImageView: UIImageView = {
        return UIImageView(image: .rightArrow24)
    }()
}

extension ChannelDetailMemberCell: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return cellTypes.count
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cellType = cellTypes[indexPath.row]
        return .init(width: cellType.cellWidth, height: cellType.cellHeight)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return .zero
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return Self.memberLineSpacing
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return Self.memberLineSpacing
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cellType = cellTypes[indexPath.row]
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellType.cellIdentifier, for: indexPath)
        if let userCell = cell as? ChannelDetailMemberListUserCell {
            let userPubkey = memberPubkeyList.value(of: indexPath.row)
            userCell.update(channelId: channelEntity?.id, userPubkey: userPubkey)
        } else if let functionCell = cell as? ChannelDetailMemberListFunctionCell {
            functionCell.cellType = cellType
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let cell = collectionView.cellForItem(at: indexPath)
        if let functionCell = cell as? ChannelDetailMemberListFunctionCell {
            switch functionCell.cellType {
            case .add:
                delegate?.didTapAddMember()
            case .remove:
                delegate?.didTapRemoveMember()
            default:
                break
            }
        } else if let userCell = cell as? ChannelDetailMemberListUserCell,
                  let pubkey = userCell.userPubkey {
            delegate?.didTapMember(pubkey: pubkey)
        }
    }
}
