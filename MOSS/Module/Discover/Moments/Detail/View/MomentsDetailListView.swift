//
//  MomentsDetailListView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import MJRefresh

class MomentsDetailListView: BaseView {

    weak var cellDelegate: MomentsDetailCellDelegate?

    let viewModel: MomentsDetailViewModel
    init(viewModel: MomentsDetailViewModel) {
        self.viewModel = viewModel
        super.init(frame: .zero)
        backgroundColor = .bgColorContainer
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func refreshDataFinished() {
        guard let postModel = viewModel.postModel else {
            return
        }
        let count = postModel.replyModels.count
        let hasMore = count < postModel.repliesCount
        if hasMore {
            tableView.mj_footer = listFooter
        } else {
            tableView.mj_footer?.endRefreshing()
            tableView.mj_footer = nil
        }
    }

    func reloadData() {
        tableView.reloadData()
    }

    @objc private func loadMoreReply() {
        Task { @MainActor in
            do {
                let hasMore = try await viewModel.loadMoreReply()
                reloadData()
                endFooterLoadMore(hasMore: hasMore)
            } catch {
                endFooterLoadMore(hasMore: true)
            }
        }
    }

    private func endFooterLoadMore(hasMore: Bool = true) {
        tableView.mj_footer?.endRefreshing()
        if !hasMore {
            tableView.mj_footer = nil
        }
    }

    // MARK: - Life Cycle

    override func setupSubviews() {
        addSubview(tableView)
    }

    override func buildConstraints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.sectionHeaderTopPadding = 0.0
        tableView.contentInsetAdjustmentBehavior = .never
        tableView.keyboardDismissMode = .onDrag
        tableView.contentInset = .init(top: 0, left: 0, bottom: SAFE_AREA_INSETS.bottom, right: 0)
        tableView.scrollIndicatorInsets = tableView.contentInset
        MomentsDetailCellType.allCases.forEach { cellType in
            tableView.register(cellType.cellClass, forCellReuseIdentifier: cellType.cellIdentifier)
        }
        return tableView
    }()

    lazy var listFooter: MomentsDetailListFooter = {
        let footer = MomentsDetailListFooter(refreshingTarget: self, refreshingAction: #selector(loadMoreReply))
        footer.setTitle("", for: .idle)
        footer.setTitle("universal_loading".localized, for: .refreshing)
        footer.setTitle("", for: .noMoreData)
        footer.stateLabel?.font = .pingFangRegular(ofSize: .bodyMedium)
        footer.stateLabel?.textColor = .textColorPlaceholder
        footer.stateLabel?.isHidden = false
        footer.labelLeftInset = 16
        return footer
    }()
}

extension MomentsDetailListView: UITableViewDataSource, UITableViewDelegate {
    var cellTypes: [MomentsDetailCellType] {
        guard let postModel = viewModel.postModel else {
            return []
        }
        var cellTypes: [MomentsDetailCellType] = []
        cellTypes.append(contentsOf: [.info, .content, .action])
        let likesCount = postModel.likesModel.likesList.count
        if likesCount > 0 {
            cellTypes.append(.likes)
        }
        let replyCount = postModel.replyModels.count
        if replyCount > 0 {
            cellTypes.append(.reply)
        }
        return cellTypes
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellTypes.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = cellTypes[indexPath.row]
        return viewModel.cellHeight(cellType: cellType)
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = cellTypes[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        if var cell = cell as? MomentsDetailCellProtocol {
            cell.configure(with: viewModel.postModel)
            cell.delegate = self.cellDelegate
        }
        return cell
    }
}
