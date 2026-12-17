//
//  MomentsFeedReplyTableView.swift
//  MOSS
//

protocol MomentsFeedReplyTableViewDelegate: AnyObject {
    func feedReplyTableView(_ tableView: MomentsFeedReplyTableView, didSelectRowAt indexPath: IndexPath)
    func feedReplyTableView(_ tableView: MomentsFeedReplyTableView, didDeleteRowAt indexPath: IndexPath)
    func feedReplyTableView(_ tableView: MomentsFeedReplyTableView, didShowMoreReply postModel: MomentsPostModel)
}

class MomentsFeedReplyTableView: UITableView {
    weak var replyDelegate: MomentsFeedReplyTableViewDelegate?

    private(set) var postModel: MomentsPostModel
    private(set) var replyModels: [MomentsPostReplyModel] = []

    init(with model: MomentsPostModel) {
        self.postModel = model
        super.init(frame: .zero, style: .plain)
        setupTableView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateUI(with model: MomentsPostModel) {
        self.postModel = model
        // Visible comments
        self.replyModels = Array(model.replyModels.prefix(AppSettings.Moments.maxVisibleReplies))
        reloadData()
    }

    private func setupTableView() {
        backgroundColor = .bgColorBottomBackground
        separatorStyle = .none
        delegate = self
        dataSource = self
        sectionHeaderTopPadding = 0.0
        contentInsetAdjustmentBehavior = .never
        isScrollEnabled = false
        contentInset = UIEdgeInsets(top: MomentsPostBaseUI.Reply.feedPaddingTB, left: 0, bottom: 0, right: 0)
        registerCell()
    }

    private func registerCell() {
        MomentsFeedReplyCellType.allCases.forEach { cellType in
            register(cellType.cellClass, forCellReuseIdentifier: cellType.cellIdentifier)
        }
    }
}

extension MomentsFeedReplyTableView: UITableViewDataSource, UITableViewDelegate {
    var sectionTypes: [MomentsFeedReplyCellType] {
        if postModel.repliesCount > AppSettings.Moments.maxVisibleReplies {
            return [.reply, .showMore]
        }
        return [.reply]
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        return sectionTypes.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch sectionTypes[section] {
        case .reply:
            return replyModels.count
        case .showMore:
            return 1
        }
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = sectionTypes[indexPath.section]
        switch cellType {
        case .showMore:
            return MomentsFeedReplyShowMoreCell.cellHeight
        case .reply:
            if let model = replyModels.value(of: indexPath.row) {
                return model.layout.feedCellHeight
            }
            return 0
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = sectionTypes[indexPath.section]
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)

        switch cellType {
        case .showMore:
            if let cell = cell as? MomentsFeedReplyShowMoreCell {
                cell.tapAction = { [weak self] in
                    guard let self else { return }
                    replyDelegate?.feedReplyTableView(self, didShowMoreReply: postModel)
                }
            }
        case .reply:
            if let cell = cell as? MomentsFeedReplyCell, let model = replyModels.value(of: indexPath.row) {
                cell.updateUI(with: model)
                cell.replyTextTapAction = { [weak self] in
                    guard let self else { return }
                    replyDelegate?.feedReplyTableView(self, didSelectRowAt: indexPath)
                }
                cell.replyDeleteAction = { [weak self] in
                    guard let self else { return }
                    replyDelegate?.feedReplyTableView(self, didDeleteRowAt: indexPath)
                }
            }
        }

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        replyDelegate?.feedReplyTableView(self, didSelectRowAt: indexPath)
    }
}
