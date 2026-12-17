//
//  MomentsDetailReplyListView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsDetailReplyListView: BaseView {

    var didSelectReplyAction: ((MomentsPostReplyModel) -> Void)?

    var replyModels: [MomentsPostReplyModel] = [] {
        didSet {
            updateUI()
        }
    }

    func updateUI() {
        tableView.reloadData()
    }

    override func setupSubviews() {
        backgroundColor = .bgColorBottomBackground
        addSubview(replyIconView)
        addSubview(tableView)
    }

    override func buildConstraints() {
        let padding = MomentsPostBaseUI.Reply.cellPaddingLR
        replyIconView.snp.makeConstraints { make in
            make.width.height.equalTo(MomentsPostBaseUI.Reply.replyIconSize)
            make.left.equalToSuperview().offset(padding)
            make.top.equalToSuperview().offset(18)
        }
        tableView.snp.makeConstraints { make in
            make.left.equalTo(replyIconView.snp.right).offset(padding)
            make.right.equalToSuperview().inset(padding)
            make.top.equalToSuperview().offset(MomentsPostBaseUI.Reply.detailPaddingTB)
            make.bottom.equalToSuperview().inset(MomentsPostBaseUI.Reply.detailPaddingTB)
        }
    }

    lazy var replyIconView: UIImageView = {
        return .init(image: .momentsReplyIconBlue)
    }()

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.sectionHeaderTopPadding = 0.0
        tableView.contentInsetAdjustmentBehavior = .never
        tableView.isScrollEnabled = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(MomentsDetailReplyListCell.self, forCellReuseIdentifier: MomentsDetailReplyListCell.cellIdentifier)
        return tableView
    }()
}

extension MomentsDetailReplyListView: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return replyModels.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let model = replyModels.value(of: indexPath.row)
        return model?.layout.detailCellHeight ?? 0.0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: MomentsDetailReplyListCell.cellIdentifier, for: indexPath)
        if let replyCell = cell as? MomentsDetailReplyListCell {
            let model = replyModels.value(of: indexPath.row)
            replyCell.replyModel = model
            replyCell.isLastCell = indexPath.row == replyModels.count - 1
            replyCell.textTapAction = { [weak self] replyModel in
                guard let replyModel else { return }
                self?.didSelectReplyAction?(replyModel)
            }
            replyCell.replyDeleteAction = { [weak self] replyModel in
                guard let replyModel else { return }
                self?.didSelectReplyAction?(replyModel)
            }
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let replyModel = replyModels.value(of: indexPath.row) else { return }
        didSelectReplyAction?(replyModel)
    }
}
