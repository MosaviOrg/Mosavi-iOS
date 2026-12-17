//
//  MineTabTableView.swift
//  MOSS
//

import UIKit
import SnapKit

class MineTabTableView: UITableView {

    // MARK: Init
    convenience init() {
        self.init(frame: .zero, style: .plain)
    }

    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        backgroundColor = .clear
        setupTableView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: Layout
    override func layoutSubviews() {
        super.layoutSubviews()
        sendSubviewToBack(headerBackView)
        headerBackView.width = width
    }

    // MARK: Setup
    private func setupTableView() {
        delegate = self
        dataSource = self
        separatorStyle = .none
        contentInsetAdjustmentBehavior = .never
        contentInset = .init(top: MineTabBaseUI.headerTopPadding, left: 0, bottom: 0, right: 0)
        setupHeaderBackView()
        registerCell()
    }

    private var headerBackView = UIView()
    private func setupHeaderBackView() {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        view.height = MineTabBaseUI.headerTopPadding
        addSubview(view)
        headerBackView = view
    }

    private func registerCell() {
        MineTabCellType.allCases.forEach { cellType in
            register(cellType.cellClass, forCellReuseIdentifier: cellType.cellIdentifier)
        }
    }
}

extension MineTabTableView: UITableViewDelegate, UITableViewDataSource {

    // MARK: Action
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let cell = tableView.cellForRow(at: indexPath) as? MineTabCellAction {
            cell.didSelectCell()
        }
    }

    // MARK: UI
    var tableViewCellTypes: [MineTabCellType] {
        return [
            .header,
            .pubkey,
            .qrcode,
            .block,
            .settings,
            .block,
            .feedback
        ]
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return tableViewCellTypes.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellType = tableViewCellTypes[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: cellType.cellIdentifier, for: indexPath)
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        if let settingsCell = cell as? MineTabSettingsCell {
            settingsCell.cellType = cellType
        } else if let qrcodeCell = cell as? MineTabQRCodeCell {
            qrcodeCell.updateUI()
        } else if let pubkeyCell = cell as? MineTabPubkeyCell {
            pubkeyCell.updateUI()
        }
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let cellType = tableViewCellTypes[indexPath.row]
        return cellType.cellHeight
    }

    // MARK: ScrollView
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let originHeight = MineTabBaseUI.headerTopPadding
        if offsetY < 0 {
            headerBackView.top = offsetY
            headerBackView.height = originHeight + abs(offsetY)
        }
    }
}
