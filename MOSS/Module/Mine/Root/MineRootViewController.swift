//
//  MineRootViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import NXNavigationExtension

class MineRootViewController: BaseViewController {

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        view.backgroundColor = .bgColorPage
        addObserver()
    }
    
    // MARK: Observer
    private func addObserver() {
        NotificationCenter.default.addObserver(self, selector: #selector(reloadData), name: AppLanguageDidChangedNotification, object: nil)
    }
    
    @objc private func reloadData() {
        tableView.reloadData()
    }

    // MARK: TableView
    var tableView = MineTabTableView()
    override func setupSubviews() {
        view.addSubview(tableView)
    }
    
    override func buildConstaints() {
        tableView.snp.makeConstraints { make in
            make.top.left.right.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }
}

extension MineRootViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .clear
    }
    override var nx_translucentNavigationBar: Bool {
        return false
    }
}
