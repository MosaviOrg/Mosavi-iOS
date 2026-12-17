//
//  SettingsPrivacyViewController+Action.swift
//  MOSS
//

import Foundation

extension SettingsPrivacyViewController {
    func enterBlockList() {
        let blockListVC = SettingsBlockListViewController()
        navigationController?.pushViewController(blockListVC, animated: true)
    }

    func enterChannelPrivacySettings() {
        let channelPrivacyVC = ChannelPrivacySettingsViewController()
        navigationController?.pushViewController(channelPrivacyVC, animated: true)
    }
}
