//
//  ChatForwardTableView+Action.swift
//  MOSS
//

extension ChatForwardTableView {
    func didSelectChat(indexPath: IndexPath) {
        guard let cell = cellForRow(at: indexPath) as? ChatForwardListCell,
              let model = cell.forwardModel else {
            return
        }
        guard model.isEnabled else {
            return
        }
        guard viewDelegate?.checkCouldSelectChat(model: model) == true else {
            return
        }
        switch model.state {
        case .unselect:
            viewDelegate?.didSelectedChat(model: model)
        case .select:
            viewDelegate?.didUnselectedChat(model: model)
        }
        cell.didSelectedCell()
    }
    
    func didSelectSearch() {
        viewDelegate?.didSelectedSearch()
    }

    func didSelectContact() {
        viewDelegate?.didSelectedContact()
    }

    func didSelectGroup() {
        viewDelegate?.didSelectedGroup()
    }

    func didSelectChannel() {
        viewDelegate?.didSelectedChannel()
    }
}
