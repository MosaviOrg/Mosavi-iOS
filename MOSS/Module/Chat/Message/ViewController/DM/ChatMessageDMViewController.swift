//
//  ChatMessageDMViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossNostrKit
import MossKit
import SnapKit

class ChatMessageDMViewController: ChatMessageBaseViewController {

    // MARK: - Init

    override func viewDidLoad() {
        super.viewDidLoad()
        refreshUI()
        addObservers()
    }

    var userEntity: UserMetadataEntity?
    private func refreshUI() {
        userEntity = UserMetadataOpr.shared.find(pubkey: pubkey)
        chatEntity = ChatOpr.shared.find(id: pubkey)
        navigationItem.titleView = titleView
    }

    // MARK: - Property

    override var titleView: UIView? {
        if let ttl = chatEntity?.metadata?.barTTL, ttl > 0 {
            return renderWithTTL(ttl: ttl)
        }

        return renderOnlyTitle()
    }

    /// Chat title only.
    private func renderOnlyTitle() -> UIView {
        titleLabel.font = .pingFangSemibold(ofSize: .titleLarge)
        titleLabel.text = userName
        return titleLabel
    }

    /// Title includes TTL.
    private func renderWithTTL(ttl: Int) -> UIView {
        let view = UIView()
        let ttlView = ChatTTLTip(ttl: ttl)

        titleLabel.font = .pingFangSemibold(ofSize: .titleMedium)
        titleLabel.text = userName

        view.addSubview(titleLabel)
        view.addSubview(ttlView)

        titleLabel.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview()
            make.height.equalTo(20)
        }
        ttlView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom)
            make.left.right.bottom.equalToSuperview()
            make.height.equalTo(16)
        }

        return view
    }

    var userName: String? {
        if let userName = userEntity?.aliasUserName {
            return userName
        } else {
            return NostrUtils.shortenPubkey(pubkey)
        }
    }

    var pubkey: String {
        return config.chatId
    }

    // MARK: - Observer

    func addObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(metadataEntityDidUpdate(_:)),
            name: .UserMetadataEntityDidUpserted,
            object: nil
        )
    }

    @objc private func metadataEntityDidUpdate(_ notification: Notification) {
        guard let id = notification.object as? String, id == pubkey else {
            return
        }
        DispatchQueue.asyncMain { [weak self] in
            self?.refreshUI()
        }
    }

    // MARK: - Override

    override func chatDidUpserted(_ notification: Notification) {
        guard let id = notification.object as? String, id == pubkey else {
            return
        }
        DispatchQueue.asyncMain { [weak self] in
            self?.refreshUI()
        }
    }

    override func beginCall(isVideo: Bool) {
        super.beginCall(isVideo: isVideo)
        let relationship = ContactRelationshipOpr.shared.getRelationship(with: pubkey)
        if relationship.contains(.blockedFromMe) {
            MSAlert.showAlert(title: "chat_panel_self_blocked_desc".localized)
        } else if relationship.contains(.blockedFromOther) || relationship.contains(.deletedFromOther) {
            MSAlert.showAlert(title: "chat_panel_oppo_blocked_desc".localized)
        } else {
            ChatCallServiceInstance.startDMCall(pubkey: pubkey, isVideo: isVideo)
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.textColor = .textColorPrimary
        label.numberOfLines = 1
        label.textAlignment = .center
        return label
    }()
}
