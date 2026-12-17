//
//  ChannelPrivacySettingsViewController.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import MossClientNet

import UIKit
import NXNavigationExtension
import SnapKit

class ChannelPrivacySettingsViewController: BaseViewController {

    private enum Layout {
        static let estimatedRowHeight = 140.0
    }

    private enum ChannelPrivacySettingsError: Error {
        case missingKeyPair
    }

    private var inviteNeedApproval: Bool {
        get {
            SettingsServiceInstance.channelPrivacySettings.inviteNeedApproval
        }
        set {
            var settings = SettingsServiceInstance.channelPrivacySettings
            settings.inviteNeedApproval = newValue
            SettingsServiceInstance.channelPrivacySettings = settings
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        navigationItem.title = "settings_privacy_channel_privacy_settings_title".localized
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(channelPrivacySettingsDidChanged),
            name: ChannelPrivacySettingsDidChangedNotification,
            object: nil
        )
        refreshInviteApprovalSetting()
    }

    override func setupSubviews() {
        view.addSubview(tableView)
    }

    override func buildConstaints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }

    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = Layout.estimatedRowHeight
        tableView.sectionHeaderTopPadding = 0
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(
            ChannelInviteApprovalCell.self,
            forCellReuseIdentifier: ChannelInviteApprovalCell.cellIdentifier
        )
        return tableView
    }()
}

extension ChannelPrivacySettingsViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }

    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}

extension ChannelPrivacySettingsViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        1
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: ChannelInviteApprovalCell.cellIdentifier,
            for: indexPath
        )
        if let cell = cell as? ChannelInviteApprovalCell {
            cell.delegate = self
            cell.isOn = inviteNeedApproval
        }
        return cell
    }
}

extension ChannelPrivacySettingsViewController: ChannelInviteApprovalCellDelegate {
    func inviteApprovalCellDidChange(isOn: Bool) {
        updateInviteApprovalSetting(isOn: isOn)
    }
}

private extension ChannelPrivacySettingsViewController {
    @objc
    func channelPrivacySettingsDidChanged() {
        tableView.reloadData()
    }

    func refreshInviteApprovalSetting() {
        Task { [weak self] in
            guard let self else { return }
            do {
                let enabled = try await requestInviteNeedApproval()
                await MainActor.run {
                    self.inviteNeedApproval = enabled
                    self.tableView.reloadData()
                }
            } catch {
                MSLogger.error("ChannelPrivacySettingsViewController refresh settings error: \(error)")
            }
        }
    }

    func updateInviteApprovalSetting(isOn: Bool) {
        let oldValue = inviteNeedApproval
        inviteNeedApproval = isOn
        tableView.reloadData()
        tableView.isUserInteractionEnabled = false
        beginLoading()

        Task { [weak self] in
            guard let self else { return }
            do {
                try await requestUpdateInviteNeedApproval(isOn)
                await MainActor.run {
                    self.inviteNeedApproval = isOn
                }
            } catch {
                await MainActor.run {
                    self.inviteNeedApproval = oldValue
                    self.tableView.reloadData()
                }
                MSLogger.error("ChannelPrivacySettingsViewController update invite approval error: \(error)")
                error.showApiErrorToast()
            }
            await MainActor.run {
                self.endLoading()
                self.tableView.isUserInteractionEnabled = true
            }
        }
    }

    func requestInviteNeedApproval() async throws -> Bool {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            throw ChannelPrivacySettingsError.missingKeyPair
        }
        let apiService = MossApiService(keyPair: keyPair)
        return try await apiService.getMyPreferences().requireApproval
    }

    func requestUpdateInviteNeedApproval(_ enabled: Bool) async throws {
        guard let keyPair = AccountServiceInstance()?.keyPair else {
            throw ChannelPrivacySettingsError.missingKeyPair
        }
        let apiService = MossApiService(keyPair: keyPair)
        let params = UserPreferencesUpdateParams(requireApproval: enabled)
        try await apiService.updateMyPreferences(params: params)
    }
}
