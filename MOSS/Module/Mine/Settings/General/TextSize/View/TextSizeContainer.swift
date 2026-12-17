//
//  TextSizeContainer.swift
//  MOSS
//

import UIKit
import SnapKit

class TextSizeContainer: UIView {

    public var sizeToken: TextSizeToken = .defaultToken {
        didSet {
            buildDemoData()
            tableView.reloadData()
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .bgColorPage
        setupSubviews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupSubviews() {
        addSubview(tableView)

        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    // MARK: UITableView
    private var cellData: [MessageTextModel] = []
    private func buildDemoData() {
        guard let keypair = AccountServiceInstance()?.keyPair else {
            return
        }

        let selfTextModel = MessageTextModel(
            messageID: "text_size_demo_self",
            userID: keypair.publicKeyHex,
            chatType: .dm,
            chatID: "text_size_demo",
            date: Date(),
            messageType: .text,
            sendStatus: .success
        )
        selfTextModel.text = "settings_text_size_showcase_self".localized
        selfTextModel.calculateLayout()
        let oppoTextModel = MessageTextModel(
            messageID: "text_size_demo_oppo",
            userID: "text_size_demo_oppo_user_id",
            chatType: .dm,
            chatID: "text_size_demo",
            date: Date(),
            messageType: .text,
            sendStatus: .success
        )
        oppoTextModel.text = "settings_text_size_showcase_oppo".localized
        oppoTextModel.calculateLayout()

        cellData = [selfTextModel, oppoTextModel]
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.sectionHeaderHeight = 0.0
        tableView.register(TextSizeDemoCell.self, forCellReuseIdentifier: TextSizeDemoCell.cellIdentifier)
        return tableView
    }()
}

extension TextSizeContainer: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return cellData.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let model = cellData.value(of: indexPath.row)
        return model?.layoutModel.cellHeight ?? 0.0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let model = cellData.value(of: indexPath.row)
        let cell = tableView.dequeueReusableCell(withIdentifier: TextSizeDemoCell.cellIdentifier,
                                                 for: indexPath)
        if let demoCell = cell as? TextSizeDemoCell {
            demoCell.textModel = model
        }
        return cell
    }
}
