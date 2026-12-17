//
//  ContactProfileViewController+Data.swift
//  MOSS
//

import Foundation
import MossKit

extension ContactProfileViewController {

    func fetchMomentsPriview() {
        Task { @MainActor in
            let result = await MomentsServiceInstance?.fetchMomentsPriview(pubkey: pubkey)
            let filterResult = result?.filter({ item in
                switch item {
                case .image, .video:
                    return true
                case .unknown:
                    return false
                }
            })
            momentsMediaItemList = filterResult ?? []
            tableView.reloadData()
        }
    }

    // Whether I blocked them
    var blockedFromMe: Bool {
        return relationshipEntity?.blocked == true
    }

    // Whether they are my contact
    var isContact: Bool {
        return contactEntity != nil
    }

    func buildCellData() {
        if isSelf {
            buildSelfCellData()
        } else {
            if isContact {
                buildContactCellData()
            } else {
                buildNotContactCellData()
            }
        }
    }

    // Contact
    private func buildContactCellData() {
        var _cellData: [ContactProfileCellType] = [.user, .pubkey]
        defer {
            cellData = _cellData
        }
        if !isEmptyString(userEntity?.about) {
            _cellData.append(.desc)
        }
        _cellData.append(contentsOf: [.separator, .moments])
        _cellData.append(contentsOf: [.separator, .message])
        if blockedFromMe {
            _cellData.append(contentsOf: [.separator, .blockFromMe])
        } else {
            _cellData.append(contentsOf: [.separator, .call])
        }
    }

    // Not contact
    private func buildNotContactCellData() {
        var _cellData: [ContactProfileCellType] = [.user, .pubkey]
        defer {
            if blockedFromMe {
                _cellData.append(contentsOf: [.separator, .blockFromMe])
            }
            cellData = _cellData
        }
        // There is no request state between the two
        guard let applyEntity else {
            _cellData.append(contentsOf: [.separator, .moments])
            _cellData.append(contentsOf: [.separator, .add])
            return
        }
        // A request exists but has expired
        if applyEntity.applyExpired {
            _cellData.append(contentsOf: [.separator, .moments])
            _cellData.append(contentsOf: [.separator, .add])
            return
        }
        // Already deleted from me
        if applyEntity.state == .added, applyEntity.deleted == .fromMe {
            _cellData.append(contentsOf: [.separator, .moments])
            _cellData.append(contentsOf: [.separator, .add])
            return
        }
        // Request pending
        if applyEntity.direction == .fromMe {
            // Self --> other
            _cellData.append(contentsOf: [.reply, .separator, .moments, .separator, .waiting])
        } else {
            // Other --> self
            _cellData.append(contentsOf: [.reply, .separator, .moments, .separator, .confirm])
        }
    }

    private func buildSelfCellData() {
        var _cellData: [ContactProfileCellType] = [.user, .pubkey]
        defer {
            cellData = _cellData
        }
        if !isEmptyString(userEntity?.about) {
            _cellData.append(.desc)
        }
        _cellData.append(contentsOf: [.separator, .moments])
        _cellData.append(contentsOf: [.separator, .message])
    }
}
