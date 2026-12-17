//
//  SettingsAboutViewController.swift
//  MOSS
//

import MossClientUI
import MossKit

class SettingsAboutViewController: BaseViewController {
    var hasNewVersion: Bool = false {
        didSet {
            tableView.reloadData()
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorBottomContainer

        checkVersionUpgrade()
    }

    // MARK: - Setup Subviews
    override func setupSubviews() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(logoView)
        contentView.addSubview(versionLabel)
        contentView.addSubview(tableView)
        contentView.addSubview(copyrightLabel)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide)
        }

        contentView.snp.makeConstraints { make in
            make.edges.equalTo(scrollView.contentLayoutGuide)
            make.width.equalTo(scrollView.frameLayoutGuide)
            // On regular screens the copyright sits at the bottom; when the height is insufficient the content expands and scrolls.
            make.height.greaterThanOrEqualTo(scrollView.frameLayoutGuide)
            make.height.equalTo(scrollView.frameLayoutGuide).priority(.low)
        }

        logoView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(20)
            make.centerX.equalToSuperview()
            make.width.height.equalTo(150)
        }

        versionLabel.snp.makeConstraints { make in
            make.top.equalTo(logoView.snp.bottom).offset(10)
            make.centerX.equalToSuperview()
        }

        tableView.snp.makeConstraints { make in
            make.top.equalTo(versionLabel.snp.bottom).offset(30)
            make.left.right.equalToSuperview()
            make.height.equalTo(cellTypes.flatMap { $0 }.reduce(0) { $0 + $1.cellHeight })
        }

        copyrightLabel.snp.makeConstraints { make in
            make.top.greaterThanOrEqualTo(tableView.snp.bottom).offset(24)
            make.left.right.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().inset(30)
        }
    }

    // MARK: - view

    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.showsVerticalScrollIndicator = false
        return scrollView
    }()

    private let contentView = UIView()

    lazy var logoView: UIImageView = {
        let logoView = UIImageView(image: .appWelcome)
        logoView.contentMode = .scaleAspectFit

        return logoView
    }()

    lazy var versionLabel: UILabel = {
        let version = UIApplication.versionName() ?? "Unknown"
        let text = "\("settings_about_v_info_v_title".localized) \(version)"

        let label = UILabel()
        label.text = text
        label.font = .pingFangRegular(ofSize: .bodyLarge)
        label.numberOfLines = 1
        label.textAlignment = .center
        label.textColor = .textColorSecondary
        return label
    }()

    private lazy var copyrightLabel: UILabel = {
        let label = UILabel()
        // Always English and not localized, so Crowdin over-the-air strings cannot override the license notice
        // (AGPL-3.0 section 0 "Appropriate Legal Notices": copyright, license and where to get the source).
        label.text = "Copyright (C) 2026 Mosavi. Licensed under the GNU AGPL v3.0, "
            + "with an additional permission under section 7.\n"
            + "Source code: https://github.com/MosaviOrg/Mosavi-iOS"
        label.font = .pingFangRegular(ofSize: 12)
        label.textColor = .textColorDisabled
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    internal var cellTypes: [[SettingsAboutCellType]] {
        let cells: [[SettingsAboutCellType]] = [[.version]]
        return cells
    }

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.showsHorizontalScrollIndicator = false
        tableView.isScrollEnabled = false  // Disable touch scrolling
        SettingsAboutCellType.allCases.forEach { cellType in
            tableView.register(cellType.cellClass, forCellReuseIdentifier: cellType.cellIdentifier)
        }
        return tableView
    }()
}

extension SettingsAboutViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorBottomContainer
    }
}
