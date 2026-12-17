//
//  SearchBaseModel+MultiSelect.swift
//  MOSS
//

extension SearchBaseModel {
    enum MultiSelectState {
        case disable
        case disabledUnselected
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
        case .disable, .disabledUnselected:
            break
        case .unselect:
            multiSelectState = .select
        case .select:
            multiSelectState = .unselect
        }
    }
}
