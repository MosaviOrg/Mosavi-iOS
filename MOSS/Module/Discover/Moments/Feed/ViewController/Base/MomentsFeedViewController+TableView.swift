//
//  MomentsFeedViewController+TableView.swift
//  MOSS
//

import MossClientUI
import MossKit
import NXNavigationExtension

extension MomentsFeedViewController: UITableViewDelegate, UITableViewDataSource {
    private func makeSectionTypes() -> [MomentsFeedCellType] {
        if manager?.initFinished == true && postList.isEmpty {
            switch source {
            case .square:
                return [.header, .emptyData]
            case .user(let pubkey):
                if pubkey == AccountServiceInstance()?.loginPubkey {
                    return [.header, .emptyData]
                } else {
                    return [.header, .invalidData]
                }
            }
        }

        var types: [MomentsFeedCellType] = [.header]
        // add banner for square
        if source == .square, let count = manager?.interactionData?.count, count > 0 {
            types.append(.banner)
        }

        types.append(.post)
        return types
    }

    func reloadHeaderCell() {
        let headerIndexPath = IndexPath(row: 0, section: 0)
        let cell = tableView.cellForRow(at: headerIndexPath)
        if let headerCell = cell as? MomentsFeedHeaderCell {
            headerCell.pubkey = momentsPubkey
        }
    }

    func reloadPostCell(at indexPath: IndexPath) {
        let cell = tableView.cellForRow(at: indexPath)
        guard let momentsCell = cell as? MomentsFeedPostCell,
              let postModel = postList.value(of: indexPath.row) else {
            return
        }
        tableView.beginUpdates()
        momentsCell.modelDidUpdated(model: postModel)
        tableView.endUpdates()
    }

    func reloadPostCell(postID: String) {
        guard let section = sectionTypes.firstIndex(of: .post),
              let row = postList.firstIndex(where: { $0.postID == postID }) else {
            return
        }
        reloadPostCell(at: IndexPath(row: row, section: section))
    }

    func reloadData() {
        reloadDataDebouncer.debounce { [weak self] in
            DispatchQueue.asyncMain { [weak self] in
                guard let self else { return }
                postList = manager?.allPostList ?? []
                sectionTypes = makeSectionTypes()
                tableView.reloadData()
            }
        }
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        return sectionTypes.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let cellType = sectionTypes[section]
        switch cellType {
        case .base:
            return 0
        case .header, .emptyData, .invalidData, .banner:
            return 1
        case .post:
            return postList.count
        }
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = sectionTypes[indexPath.section]
        switch cellType {
        case .base:
            return 0
        case .header:
            return MomentsFeedHeaderCell.height
        case .post:
            if let model = postList.value(of: indexPath.row) {
                return model.layout.cellHeight
            }
            return 0
        case .emptyData:
            return MomentsFeedEmptyDataCell.height
        case .invalidData:
            return MomentsFeedInvalidDataCell.height
        case .banner:
            return MomentsFeedBannerCell.cellHeight
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = sectionTypes[indexPath.section]
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if let baseCell = cell as? MomentsFeedBaseCell {
            baseCell.source = source
            baseCell.delegate = self
        }
        if let headerCell = cell as? MomentsFeedHeaderCell {
            headerCell.pubkey = momentsPubkey
            refreshView.addToSuperview(headerCell)
        }
        if let momentsCell = cell as? MomentsFeedPostCell, let model = postList.value(of: indexPath.row) {
            momentsCell.configure(with: model)
        }
        if let bannerCell = cell as? MomentsFeedBannerCell {
            bannerCell.updateUI(data: manager?.interactionData)
        }

        return cell
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if let baseCell = cell as? MomentsFeedBaseCell {
            baseCell.cellWillDisplay(indexPath: indexPath)
        }
    }

    func tableView(_ tableView: UITableView, didEndDisplaying cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if let baseCell = cell as? MomentsFeedBaseCell {
            baseCell.cellDidEndDisplaying(indexPath: indexPath)
        }
    }
}
