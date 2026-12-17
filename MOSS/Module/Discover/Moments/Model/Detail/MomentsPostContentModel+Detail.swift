//
//  MomentsPostContentModel+Detail.swift
//  MOSS
//

import MossClientDB

extension MomentsPostContentModel {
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
        self.layout.textLayout.maxWidth = MomentsPostBaseUI.Detail.maxContentWidth
        self.layout.textLayout.overflowState = .ignore
        self.updateModel(with: detailPostEntity)
    }

    func copyAsDetail() -> MomentsPostContentModel {
        let copy = MomentsPostContentModel()
        copy.content = self.content
        copy.attributedText = self.attributedText
        copy.mediaList = self.mediaList
        copy.isDetail = true
        copy.layout.textLayout.maxWidth = MomentsPostBaseUI.Detail.maxContentWidth
        copy.layout.textLayout.overflowState = .ignore
        copy.calculateLayout()
        return copy
    }
}
