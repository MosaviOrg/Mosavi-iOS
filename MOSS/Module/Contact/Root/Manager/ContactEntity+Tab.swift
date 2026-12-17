//
//  ContactEntity+Tab.swift
//  MOSS
//

import MossClientDB

extension ContactEntity {
    enum MultiSelectState {
        case disable
        case unselect
        case select
    }

    static var multiSelectStateKey: UInt8 = 0
    var multiSelectState: MultiSelectState {
        get {
            objc_getAssociatedObject(self, &ContactEntity.multiSelectStateKey) as? MultiSelectState ?? .unselect
        }
        set {
            objc_setAssociatedObject(self, &ContactEntity.multiSelectStateKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    func reverseMultiSelectState() {
        switch multiSelectState {
        case .disable:
            return
        case .unselect:
            multiSelectState = .select
        case .select:
            multiSelectState = .unselect
        }
    }
}
