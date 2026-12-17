//
//  ChatMessageTeamViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

class ChatMessageTeamViewController: ChatMessageBaseViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        refreshUI()
    }

    var teamEntity: ServerMetadataEntity?
    func refreshUI() {
        self.teamEntity = ServerMetadataOpr.shared.find(id: config.chatId, lang: SettingsServiceInstance.appLanguage)
        navigationItem.titleView = titleView

        titleLabel.text = teamEntity?.name ?? "official_team_name".localized
        if let nameColor = teamEntity?.nameColor {
            titleLabel.textColor = UIColor.color(hexString: nameColor)
        }

        chatBar.isHidden = true
    }

    override func updateMessageView(needsLayout: Bool = true) {
        guard let nx_navigationBar else {
            return
        }
        messageView.width = view.width
        messageView.height = view.height - ChatBarTeamView.viewHeight - SAFE_AREA_INSETS.bottom - nx_navigationBar.bottom
        messageView.top = nx_navigationBar.bottom
        // Consistent with the base class; the first screen can skip early layout.
        if needsLayout {
            messageView.setNeedsLayout()
            messageView.layoutIfNeeded()
        }
    }

    override func setupSubviews() {
        super.setupSubviews()
        view.addSubview(chatBarTeamView)
    }

    override func buildConstaints() {
        super.buildConstaints()

        chatBarTeamView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalTo(view).offset(-SAFE_AREA_INSETS.bottom)
            make.height.equalTo(ChatBarTeamView.viewHeight)
        }
    }

    // MARK: - override

    override var titleView: UIView? {
        let view = UIView()
        view.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        return view
    }

    override var moreButtonImage: UIImage {
        return .chatUser24
    }

    override func moreButtonAction() {
        // enter team profile
        if let teamEntity {
            ContactServiceInstance()?.pushTeamProfile(with: teamEntity)
        }
    }

    // MARK: - sub views

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.textAlignment = .center
        return label
    }()

    lazy var chatBarTeamView: ChatBarTeamView = {
        let chatBar = ChatBarTeamView()
        chatBar.delegate = self
        return chatBar
    }()
}
