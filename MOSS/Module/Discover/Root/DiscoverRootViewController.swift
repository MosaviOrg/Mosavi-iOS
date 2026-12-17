//
//  DiscoverRootViewController.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class DiscoverRootViewController: BaseViewController {

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    let viewModel: DiscoverTabViewModel = DiscoverTabViewModel()
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        navigationItem.title = "discover_tab_name".localized

        addObserver()
    }

    func reloadData() {
        DispatchQueue.asyncMain {
            self.tableView.reloadData()
        }
    }

    // MARK: UI
    override func setupSubviews() {
        view.addSubview(tableView)
    }

    override func buildConstaints() {
        tableView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }

    lazy var tableView: DiscoverTabTableView = {
        let tableView = DiscoverTabTableView(viewModel: viewModel)
        return tableView
    }()
}

extension DiscoverRootViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
