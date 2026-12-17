//
//  ChatBurnAfterReadSettingsViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

class ChatBurnAfterReadSettingsViewController: BaseViewController {
    let chatEntity: ChatEntity

    var selectedTTLContent: BurnAfterReadTTLContent? {
        didSet {
            tableView.reloadData()
        }
    }

    init(chatEntity: ChatEntity) {
        self.chatEntity = chatEntity
        super.init(nibName: nil, bundle: nil)
        self.selectedTTLContent = getTTLContent()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        title = "chat_disappear_msg_generic_name".localized
    }

    override func setupSubviews() {
        super.setupSubviews()
        view.addSubview(navigationBar)
        view.addSubview(descLabel)
        view.addSubview(tableView)
    }

    override func buildConstaints() {
        super.buildConstaints()

        navigationBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.height.equalTo(NAVI_BAR_HEIGHT)
        }
        descLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(16)
            make.top.equalTo(navigationBar.snp.bottom).offset(8)
        }
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(descLabel.snp.bottom).offset(8)
            make.bottom.equalToSuperview()
        }
    }

    // MARK: - view
    lazy var navigationBar: NavigationBar = {
        let bar = NavigationBar()
        bar.title = "chat_disappear_msg_generic_name".localized
        bar.cancelButton.addActionBlock { [weak self] _ in
            self?.dismiss(animated: true)
        }
        bar.doneButton.addTarget(self, action: #selector(sendButtonTapped), for: .touchUpInside)
        bar.doneButton.titleText = "universal_done_button".localized
        return bar
    }()

    lazy var descLabel: UILabel = {
        let label = UILabel()
        label.text = "chat_disappear_msg_private_timer_page_below_title_tip".localized
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorPlaceholder
        label.numberOfLines = 0
        return label
    }()

    lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        ChatBurnAfterReadSettingsCellType.allCases.forEach { type in
            tableView.register(type.cellClass, forCellReuseIdentifier: type.cellIdentifier)
        }
        return tableView
    }()

    lazy var customTimeView: ChatBurnAfterReadCustomTimeView = {
        let view = ChatBurnAfterReadCustomTimeView()
        view.delegate = self
        return view
    }()
}
