//
//  MomentsPostLocalInfoModel.swift
//  MOSS
//

import MossClientDB

class MomentsPostLocalInfoModel {

    /// Local publishing status of a post
    /// * 0 - Initial state (queued, not started)
    /// * 1 - Compressing
    /// * 2 - Uploading
    /// * 3 - Publishing
    /// * 4 - Published
    /// * 5 - Publish failed
    enum Status: Int {
        case pending = 0
        case compressing = 1
        case uploading = 2
        case publishing = 3
        case succeeded = 4
        case failed = 5
    }

    var status: Status = .pending
    var lastError: String?
    var updatedAt: Int64 = 0

    init(with localEntity: LocalPostEntity) {
        self.status = Status(rawValue: localEntity.status) ?? .pending
        self.lastError = localEntity.lastError
        self.updatedAt = localEntity.updatedAt
        calculateLayout()
    }

    var height: CGFloat = MomentsPostBaseUI.LocalInfo.contentHeight

    func calculateLayout() {

    }
}
