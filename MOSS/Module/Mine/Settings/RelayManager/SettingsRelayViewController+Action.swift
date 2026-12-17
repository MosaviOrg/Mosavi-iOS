//
//  SettingsRelayViewController+Action.swift
//  MOSS
//

import MossClientUI
import Foundation

extension SettingsRelayViewController {
    func relayUsingStateAction(relayInfo: SettingsRelayInfo) {
        if relayInfo.usingState == .using {
            showDisableRelaySheet(relayInfo: relayInfo)
        } else {
            viewModel.updateRelayInfoUsingState(relayInfo: relayInfo)
        }
    }

    private func showDisableRelaySheet(relayInfo: SettingsRelayInfo) {
        var config = MSSheetConfiguration.default()
        config.fromViewController = self
        config.messageText = "relays_disconnect_popup_desc".localized
        config.redButtonText = "relays_disconnect_popup_button".localized
        config.redButtonAction = { [weak self] in
            self?.disableRelay(relayInfo: relayInfo)
        }

        MSSheet.showSheet(config: config)
    }

    private func disableRelay(relayInfo: SettingsRelayInfo) {
        viewModel.updateRelayInfoUsingState(relayInfo: relayInfo)
    }
}
