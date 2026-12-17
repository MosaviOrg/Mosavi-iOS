//
//  MomentsPostLikesModel+Detail.swift
//  MOSS
//

import MossClientDB

extension MomentsPostLikesModel {
    static var isDetailKey: UInt8 = 0
    var isDetail: Bool {
        get {
            return objc_getAssociatedObject(self, &Self.isDetailKey) as? Bool ?? false
        }
        set {
             objc_setAssociatedObject(self, &Self.isDetailKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    convenience init(detailPostEntity: PostEntity) {
        self.init()
        self.isDetail = true
        self.updateModel(with: detailPostEntity)
    }

    func copyAsDetail() -> MomentsPostLikesModel {
        let copy = MomentsPostLikesModel()
        copy.isDetail = true
        copy.safeSetLikesList(self.likesList, count: self.likesCount)
        copy.buildDetailAvatarList()
        copy.calculateLayout()
        return copy
    }

    func buildDetailAvatarList() {
        var avatars = [String]()
        likesList.forEach { entity in
            let userModel = userManager?.userModel(for: entity.authorPubkey)
            if let avatarURL = userModel?.avatarURL {
                avatars.append(avatarURL.absoluteString)
            } else {
                avatars.append("")  // Append an empty string placeholder when there is no avatar
            }
        }
        avatarList = avatars
    }
}
