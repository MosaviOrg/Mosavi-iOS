//
//  ChatMessageTopView.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import MossKit

@objc
protocol ChatMessageTopViewDelegate: AnyObject {
    @objc optional func requestAction()
    @objc optional func notificationAction()
    @objc optional func groupCallJoinAction()
}

class ChatMessageTopView: BaseView {

    weak var delegate: ChatMessageTopViewDelegate?

    init() {
        let width = SCREEN_WIDTH
        let height = 0.0
        super.init(frame: .init(x: 0.0, y: 0.0, width: width, height: height))
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Data

    var cellData: [ChatMessageTopCellType] = []
    var requestCount = 0
    var notificationText: String?
    var callingMembers: [String]?
    var showCallingDetail = false

    /// Overridden by subclasses: assembles cellData and display data.
    func reloadCellData() {
        setCellData([])
    }

    func didSelect(cellType: ChatMessageTopCellType) {
        switch cellType {
        case .groupCall, .groupCallDetail:
            showCallingDetail = !showCallingDetail
            UIView.animate(withDuration: 0.25) {
                self.reloadCellData()
                self.setNeedsLayout()
                self.layoutIfNeeded()
            }
        default:
            break
        }
    }

    func setCellData(_ result: [ChatMessageTopCellType]) {
        self.cellData = result
        updateUI()
        tableView.reloadData()
    }

    func updateUI() {
        self.backgroundColor = .clear

        var height = 0.0
        cellData.forEach { cellType in
            height += cellType.cellHeight
        }
        if height > 0 {
            self.height = height + 4.0
        } else {
            self.height = 0
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(tableView)
//        addSubview(separatorLine)
    }

    override func buildConstraints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
//        separatorLine.snp.makeConstraints { make in
//            make.left.bottom.right.equalToSuperview()
//            make.height.equalTo(UIDevice.onePixel)
//        }
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.isScrollEnabled = false
        ChatMessageTopCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()

//    lazy var separatorLine: UIView = {
//        let view = UIView()
//        view.backgroundColor = .componentStroke
//        return view
//    }()
}
