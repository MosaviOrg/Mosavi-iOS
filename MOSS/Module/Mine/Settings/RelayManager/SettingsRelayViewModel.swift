//
//  SettingsRelayViewModel.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import Foundation
import Combine
import MossClientRelay
import MossClientNet
import MossKit
import MossNostrKit
import MossNostrKitRelay

class SettingsRelayViewModel {
    enum TableViewSection: Int, CaseIterable {
        case add = 0
        case using = 1
        case unused = 2
    }

    // MARK: Init
    weak var relayVC: SettingsRelayViewController?
    var relayTester = RelayConnectTester(requestPreparer: { url in
        let request = URLRequest(url: url)
        guard let keyPair = RelayClient.config?.keyPair else {
            return request
        }
        return GatewayAuth.signRequest(urlRequest: request, keyPair: keyPair)
    })
    var testerSubscription: AnyCancellable?
    init() {
        initRelayInfoArray()
        addRelayTesterObserver()
    }

    deinit {
//        relayTester.clearTester()
        testerSubscription?.cancel()
    }

    // MARK: Relay
    private func addRelayTesterObserver() {
        testerSubscription = relayTester.result
            .receive(on: DispatchQueue.main)
            .sink { [weak self] result in
                guard let self else { return }
                if result.state == .connecting { return }
                if let usingRelayInfoIndex = relayUsingArray.firstIndex(where: { relayInfo in
                    relayInfo.relayURL == result.relayURL
                }) {
                    var usingRelayInfo = relayUsingArray[usingRelayInfoIndex]
                    usingRelayInfo.connectState = result.state
                    usingRelayInfo.speed = result.speed
                    relayUsingArray[usingRelayInfoIndex] = usingRelayInfo
                }
                if let unuseRelayInfoIndex = relayUnuseArray.firstIndex(where: { relayInfo in
                    relayInfo.relayURL == result.relayURL
                }) {
                    var unuseRelayInfo = relayUnuseArray[unuseRelayInfoIndex]
                    unuseRelayInfo.connectState = result.state
                    unuseRelayInfo.speed = result.speed
                    relayUnuseArray[unuseRelayInfoIndex] = unuseRelayInfo
                }
                reloadTableView()
            }
    }

    var relayUsingArray = [SettingsRelayInfo]()
    var relayUnuseArray = [SettingsRelayInfo]()

    func initRelayInfoArray() {
        if let relayURLSet = RelayManageServiceInstance()?.userRelayManageList?.usingItemURLSet {
            var infos = Set<SettingsRelayInfo>()
            relayURLSet.forEach { url in
                let info = SettingsRelayInfo(relayURL: url)
                infos.insert(info)
            }
            relayUsingArray = Array(infos)
        }
        if let relayURLSet = RelayManageServiceInstance()?.userRelayManageList?.unusdItemURLSet {
            var infos = Set<SettingsRelayInfo>()
            relayURLSet.forEach { url in
                let info = SettingsRelayInfo(relayURL: url, usingState: .unused)
                infos.insert(info)
            }
            relayUnuseArray = Array(infos)
        }
        reloadTableView()
    }

    func updateRelayInfoUsingState(relayInfo: SettingsRelayInfo?) {
        guard let relayInfo else { return }
        if relayInfo.usingState == .using {
            relayUsingArray.removeAll { $0.relayURL == relayInfo.relayURL }
            var newRelayInfo = relayInfo
            newRelayInfo.usingState = .unused
            relayUnuseArray.append(newRelayInfo)
            //
            RelayManageServiceInstance()?.operateRelayItem(with: relayInfo.relayURL, operating: .disable)
        } else if relayInfo.usingState == .unused {
            relayUnuseArray.removeAll { $0.relayURL == relayInfo.relayURL }
            var newRelayInfo = relayInfo
            newRelayInfo.usingState = .using
            relayUsingArray.append(newRelayInfo)
            //
            RelayManageServiceInstance()?.operateRelayItem(with: relayInfo.relayURL, operating: .enable)
        }
        reloadTableView()
    }

    func testRelaySpeed(relayInfo: SettingsRelayInfo?) {
        guard let relayInfo else { return }
        switch relayInfo.connectState {
        case .notConnected, .connecting:
            relayTester.test(relayURL: relayInfo.relayURL)
        default:
            break
        }
    }

    func enterRelayAddPage() {
        let relayAddVC = RelayAddViewController()
        relayAddVC.modalPresentationStyle = .fullScreen
        relayAddVC.doneBlock = { [weak self] url in
            guard let self else { return }
            let relayInfo = SettingsRelayInfo(relayURL: url)
            relayUsingArray.removeAll { $0.relayURL == relayInfo.relayURL }
            relayUnuseArray.removeAll { $0.relayURL == relayInfo.relayURL }
            relayUsingArray.append(relayInfo)
            RelayManageServiceInstance()?.operateRelayItem(with: url, operating: .add)
            reloadTableView()
        }
        relayVC?.present(relayAddVC, animated: true)
    }

    var relayDetailMap = [URL: RelayInfo]()
    func enterRelayDetailPage(relayInfo: SettingsRelayInfo) {
        guard let relayVC = self.relayVC else { return }
        if let relayDetail = relayDetailMap[relayInfo.relayURL] {
            pushRelayDetail(relayInfo: relayDetail, relayURL: relayInfo.relayURL)
            return
        }

        let loadingView = MSAlert.loadingToast(from: relayVC)
        loadingView.presentAlert()
        GetRelayInfo.fetch(relayURL: relayInfo.relayURL) { [weak self] result in
            loadingView.dismissAlert()
            guard let self else { return }
            switch result {
            case .success(let relayDetail):
                MSLogger.info("GetRelayInfo detail: \(relayDetail)", category: .relay)
                relayDetailMap[relayInfo.relayURL] = relayDetail
                pushRelayDetail(relayInfo: relayDetail, relayURL: relayInfo.relayURL)
            case .failure(let error):
                MSLogger.error("GetRelayInfo error: \(error)", category: .relay)
                pushRelayDetail(relayInfo: nil, relayURL: relayInfo.relayURL)
            }
        }
    }

    func pushRelayDetail(relayInfo: RelayInfo?, relayURL: URL) {
//        guard let relayInfo else {
//            MSAlert.showToast(title: "relays_detail_not_exist".localized)
//            return
//        }
        let relayDetailVC = RelayDetailViewController(relayInfo: relayInfo, relayURL: relayURL)
        relayDetailVC.relayDeleteBlock = { [weak self] url in
            guard let self else { return }
            relayUsingArray.removeAll { $0.relayURL == url }
            relayUnuseArray.removeAll { $0.relayURL == url }
            RelayManageServiceInstance()?.operateRelayItem(with: relayURL, operating: .remove)
            reloadTableView()
        }
        relayVC?.navigationController?.pushViewController(relayDetailVC, animated: true)
    }

    // MARK: DataSource
    func reloadTableView() {
        if let relayVC {
            relayVC.tableView.reloadData()
        }
    }

    func numberOfSections() -> Int {
        if isEmptyArray(relayUsingArray) && isEmptyArray(relayUnuseArray) {
            return 0
        }
        return TableViewSection.allCases.count
    }

    func numberOfRows(for section: Int) -> Int {
        if section == TableViewSection.add.rawValue {
            return 1
        } else if section == TableViewSection.using.rawValue {
            let usingCount = relayUsingArray.count
            return usingCount == 0 ? 3 : (3 + usingCount + (usingCount + 1))
        } else if section == TableViewSection.unused.rawValue {
            let unusedCount = relayUnuseArray.count
            return unusedCount == 0 ? 3 : (3 + unusedCount + (unusedCount + 1))
        }
        return 0
    }

    func cellRelayInfo(for indexPath: IndexPath) -> SettingsRelayInfo? {
        guard let cellType = cellType(for: indexPath) else { return nil }
        guard cellType == .info else { return nil }

        let indexOfArray = (indexPath.row - 2) / 2
        if indexPath.section == TableViewSection.using.rawValue {
            return relayUsingArray[indexOfArray]
        } else if indexPath.section == TableViewSection.unused.rawValue {
            return relayUnuseArray[indexOfArray]
        }
        return nil
    }

    func cellType(for indexPath: IndexPath) -> SettingsRelayCellType? {
        guard let relayVC else { return nil }
        let rowsInSection = relayVC.tableView.numberOfRows(inSection: indexPath.section)
        if indexPath.section == TableViewSection.add.rawValue {
            return .add
        } else if indexPath.section == TableViewSection.using.rawValue ||
                    indexPath.section == TableViewSection.unused.rawValue {
            let row = indexPath.row
            if row == 0 || row == rowsInSection-1 {
                // Title cell header & footer
                return .titleHeader
            } else if row == 1 {
                // Title cell
                return .title
            } else {
                // Info cell
                let rowsInInfo = rowsInSection - 3
                let infoRow = row - 2
                if infoRow == 0 {
                    return .infoHeader
                } else if infoRow == rowsInInfo-1 {
                    return .infoFooter
                } else if infoRow % 2 == 0 {
                    return .infoSeparator
                } else {
                    return .info
                }
            }
        }
        return nil
    }
}
