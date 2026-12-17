//
//  ChatForwardSendTableView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

extension ForwardSharedData {
    var sendCellType: ChatForwardSendCellType {
        if count == 1, let firstItem {
            switch firstItem {
            case .text:
                return .text
            case .url:
                return .url
            case .image:
                return .image
            case .video:
                return .video
            case .file:
                return .file
            case .contact:
                return .contact
            case .groupShare:
                return .groupShare
            case .channelShare:
                return .channelShare
            }
        }
        return .multiItems
    }
}

class ChatForwardSendTableView: BaseView {

    static func contentMaxHeight(
        chatModels: [ForwardChatModel],
        sharedData: ForwardSharedData
    ) -> CGFloat {
        var height: CGFloat = 0.0
        let count = chatModels.count
        height += ChatForwardSendChatCell.cellHeight * CGFloat(count)
        let dataType = sharedData.sendCellType
        height += dataType.cellHeight(sharedData: sharedData)
        return height
    }

    // MARK: - Data

    private(set) var chatModels: [ForwardChatModel] = []
    private(set) var sharedData: ForwardSharedData?

    var sectionType: [ChatForwardSendCellType] {
        var types: [ChatForwardSendCellType] = [.chat]
        guard let sharedData else {
            return types
        }
        types.append(sharedData.sendCellType)
        return types
    }

    func reloadData(chatModels: [ForwardChatModel], sharedData: ForwardSharedData?) {
        self.chatModels = chatModels
        self.sharedData = sharedData
        tableView.reloadData()
    }

    // MARK: UI

    override func layoutSubviews() {
        super.layoutSubviews()
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            let contentHeight = self.tableView.contentSize.height
            let tableHeight = self.tableView.frame.height
            self.tableView.isScrollEnabled = contentHeight > tableHeight
        }
    }

    override func setupSubviews() {
        addSubview(tableView)
        addSubview(topMaskView)
        addSubview(bottomMaskView)
    }

    override func buildConstraints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        topMaskView.snp.makeConstraints { make in
            make.left.right.top.equalToSuperview()
            make.height.equalTo(28)
        }
        bottomMaskView.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
            make.height.equalTo(28)
        }
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.delegate = self
        tableView.dataSource = self
        tableView.sectionHeaderTopPadding = 0.0
        ChatForwardSendCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()

    lazy var topMaskView: DirectionalGradientView = {
        let view = DirectionalGradientView()
        view.direction = .top
        view.baseColor = .bgColorPage
        view.isHidden = true
        return view
    }()

    lazy var bottomMaskView: DirectionalGradientView = {
        let view = DirectionalGradientView()
        view.direction = .bottom
        view.baseColor = .bgColorPage
        view.isHidden = true
        return view
    }()
}
