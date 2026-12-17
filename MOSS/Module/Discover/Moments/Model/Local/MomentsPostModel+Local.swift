//
//  MomentsPostModel+Local.swift
//  MOSS
//

import MossClientDB

extension MomentsPostModel {

    private static var localInfoModelKey: UInt8 = 0
    var localInfoModel: MomentsPostLocalInfoModel? {
        get {
            objc_getAssociatedObject(self, &Self.localInfoModelKey) as? MomentsPostLocalInfoModel
        }
        set {
            objc_setAssociatedObject(self, &Self.localInfoModelKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    convenience init(localPostEntity: LocalPostEntity) {
        self.init(postID: localPostEntity.localPostID,
                  pubkey: localPostEntity.pubkey,
                  publishedAt: localPostEntity.createdAt)
        updateModel(with: localPostEntity)
    }

    /// PostModel is local post or not
    var isLocalPost: Bool {
        return postID.hasPrefix(LocalPostEntity.LocalPostIDPrefix)
    }

    func updateModel(with localEntity: LocalPostEntity) {
        self.contentModel.updateModel(with: localEntity)
        self.localInfoModel = MomentsPostLocalInfoModel(with: localEntity)
        calculateLayout()
    }
}
