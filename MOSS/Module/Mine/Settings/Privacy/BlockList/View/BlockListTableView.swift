//
//  BlockListTableView.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import SCIndexView
import OrderedCollections

protocol BlockListTableViewDelegate: AnyObject {
    func didSelectedSearch()
    func didSelectedUser(user: UserMetadataEntity)
}

class BlockListTableView: UITableView {

    weak var listDelegate: BlockListTableViewDelegate?

    // MARK: Init
    convenience init() {
        self.init(frame: .zero, style: .plain)
    }

    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        backgroundColor = .bgColorContainer
        setupTableView()
        refreshBlockList()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        sendSubviewToBack(searchBackView)
        searchBackView.width = width
    }

    public func showIndicator(show: Bool) {
        if show {
            configIndicatorData()
        } else {
            removeIndicatorData()
        }
    }

    // MARK: Data

    var userData: OrderedDictionary<Character, [UserMetadataEntity]> = [:]
    var noLatinData: [UserMetadataEntity] = []
    public func refreshBlockList() {
        DispatchQueue.global(qos: .default).async { [self] in
            var _latinData: [Character: [UserMetadataEntity]] = [:]
            var _noLatinData: [UserMetadataEntity] = []
            let list: [UserMetadataEntity] = ContactRelationshipOpr.shared.blockedList()
            list.forEach { userMetadata in
                if let nameLatin = userMetadata.aliasUserName.latinString(),
                   let firstLatin = nameLatin.first,
                   firstLatin.isLetter {
                    _latinData[firstLatin, default: []].append(userMetadata)
                } else {
                    _noLatinData.append(userMetadata)
                }
            }
            // sort in every value array
            for (key, var value) in _latinData {
                value.sort { entity1, entity2 in
                    let name1 = entity1.aliasUserName.latinString() ?? ""
                    let name2 = entity2.aliasUserName.latinString() ?? ""
                    return name1 < name2
                }
                _latinData[key] = value
            }

            // sort data key
            var latinData = OrderedDictionary(uniqueKeysWithValues: _latinData)
            latinData.sort { $0.key < $1.key }
            _noLatinData.sort { entity1, entity2 in
                let name1 = entity1.aliasUserName.latinString() ?? ""
                let name2 = entity2.aliasUserName.latinString() ?? ""
                return name1 < name2
            }

            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                self.userData = latinData
                self.noLatinData = _noLatinData
                self.configIndicatorData()
                self.reloadData()
                self.setupEmptyView()
            }
        }
    }

    private func setupEmptyView() {
        if (userData.count + noLatinData.count) <= 0 {
            self.addEmptyView(emptyImage: .defaultData, emptyText: "empty_list_blocklist".localized)
        } else {
            self.removeEmptyView()
        }
    }

    // MARK: UI

    private func setupTableView() {
        separatorStyle = .none
        delegate = self
        dataSource = self
        sectionHeaderTopPadding = 0.0
        contentInsetAdjustmentBehavior = .never
        setupBackView()
        registerCell()
        configIndicatorUI()
    }

    var searchBackView = UIView()
    private func setupBackView() {
        searchBackView.backgroundColor = .bgColorPage
        addSubview(searchBackView)
    }

    private func registerCell() {
        ContactTabCellType.allCases.forEach { type in
            register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        register(ContactTabUserHeader.self, forHeaderFooterViewReuseIdentifier: ContactTabUserHeader.headerIdentifier)
    }
}

extension BlockListTableView {
    private func configIndicatorUI() {
        let config = SCIndexViewConfiguration()
        config.indicatorHeight = 40.0
        config.indicatorBackgroundColor = .gray6
        config.indicatorTextFont = .pingFangSemibold(ofSize: .headlineSmall)
        config.indicatorTextColor = .white100
        config.indicatorRightMargin = 30.0

        config.indexItemTextFont = .pingFangRegular(ofSize: .bodyExtraSmall)
        config.indexItemTextColor = .gray6
        config.indexItemSelectedTextFont = .pingFangRegular(ofSize: .bodyExtraSmall)
        config.indexItemSelectedTextColor = .white100
        config.indexItemSelectedBackgroundColor = .brand7
        config.indexItemRightMargin = 8.0
        config.indexItemHeight = 16.0

        sc_indexViewConfiguration = config
    }

    private func configIndicatorData() {
        var letters = [String]()
        letters.append(UITableView.indexSearch)
        userData.keys.forEach { char in
            letters.append(String(char))
        }
        if noLatinData.count > 0 {
            letters.append("#")
        }
        sc_indexViewDataSource = letters
        sc_startSection = 1
    }

    private func removeIndicatorData() {
        sc_indexViewDataSource = []
    }
}
