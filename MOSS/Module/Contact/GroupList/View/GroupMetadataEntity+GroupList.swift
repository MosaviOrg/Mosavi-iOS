//
//  GroupMetadataEntity+GroupList.swift
//  MOSS
//

import MossClientDB

extension GroupMetadataEntity {
    static var memberCountKey: UInt8 = 0
    var memberCount: Int {
        get {
            return objc_getAssociatedObject(self, &Self.memberCountKey) as? Int ?? 0
        }
        set {
            objc_setAssociatedObject(self, &Self.memberCountKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    enum MultiSelectState {
        case disable
        case unselect
        case select
    }

    static var mutiSelectStateKey: UInt8 = 0
    var multiSelectState: MultiSelectState {
        get {
            return objc_getAssociatedObject(self, &Self.mutiSelectStateKey) as? MultiSelectState ?? .unselect
        }
        set {
            objc_setAssociatedObject(self, &Self.mutiSelectStateKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    func reverseMultiSelectState() {
        switch multiSelectState {
        case .disable:
            break
        case .unselect:
            multiSelectState = .select
        case .select:
            multiSelectState = .unselect
        }
    }
}
