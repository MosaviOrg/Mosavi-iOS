//
//  MomentsPostContentModel+Local.swift
//  MOSS
//

import MossClientDB

extension MomentsPostContentModel {
    convenience init(with localEntity: LocalPostEntity) {
        self.init()
        updateModel(with: localEntity)
    }
    
    func updateModel(with localEntity: LocalPostEntity) {
        self.content = localEntity.content
        self.parsedTexts = localEntity.parsedTexts
        self.mediaList = localEntity.mediaList
        buildContents()
        calculateLayout()
    }
}
