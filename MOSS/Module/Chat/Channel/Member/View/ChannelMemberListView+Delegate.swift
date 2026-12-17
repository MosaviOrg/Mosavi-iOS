//
//  ChannelMemberListView+Delegate.swift
//  MOSS
//

import MossKit

extension ChannelMemberListView: UITableViewDataSource, UITableViewDelegate {
    // MARK: - UITableViewDataSource

    func numberOfSections(in tableView: UITableView) -> Int {
        return sections.count + mentionAllSectionOffset
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isMentionAllSection(section) {
            return 1
        }
        return sections[dataSectionIndex(section)].members.count
    }

    // MARK: - UITableViewDelegate

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return ChatBaseUI.Member.UserCellHeight
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if isMentionAllSection(section) || !showsSectionHeaders {
            return .leastNormalMagnitude
        }
        return Layout.sectionHeaderHeight
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if isMentionAllSection(section) || !showsSectionHeaders {
            return nil
        }
        let header = tableView.dequeueReusableHeaderFooterView(
            withIdentifier: ChannelMemberListSectionHeader.headerIdentifier
        )
        if let sectionHeader = header as? ChannelMemberListSectionHeader {
            sectionHeader.mark = sections[dataSectionIndex(section)].title
        }
        return header
    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        if isMentionAllSection(section) {
            // Spacing between mentionAll and the first member group
            return Layout.mentionAllFooterSpacing
        }
        return .leastNormalMagnitude
    }

    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        guard isMentionAllSection(section) else {
            return nil
        }
        let view = UIView()
        view.backgroundColor = .bgColorPage
        return view
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if isMentionAllSection(indexPath.section) {
            return tableView.dequeueReusableCell(
                withIdentifier: ChatMemberListMentionAllCell.cellIdentifier,
                for: indexPath
            )
        }
        let cell = tableView.dequeueReusableCell(
            withIdentifier: ChatMemberListUserCell.cellIdentifier,
            for: indexPath
        )
        guard let userCell = cell as? ChatMemberListUserCell else {
            return cell
        }
        let member = sections[dataSectionIndex(indexPath.section)].members[indexPath.row]
        let model = member.makeChatMemberModel()
        model.state = delegate?.memberListView(self, stateFor: member) ?? .unselect
        userCell.layoutStyle = mode.userLayoutStyle
        userCell.model = model
        return userCell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if isMentionAllSection(indexPath.section) {
            delegate?.memberListViewDidSelectMentionAll(self)
            return
        }

        let member = sections[dataSectionIndex(indexPath.section)].members[indexPath.row]
        let state = delegate?.memberListView(self, stateFor: member) ?? .unselect
        guard state != .disable, state != .disabledUnselected else {
            return
        }
        delegate?.memberListView(self, didSelect: member)
    }
}

private extension ChannelMemberListView {
    enum Layout {
        static let sectionHeaderHeight: CGFloat = 30.0
        static let mentionAllFooterSpacing: CGFloat = 8.0
    }

    /// When the mention scenario shows @all, the data group sections must all shift back
    var mentionAllSectionOffset: Int {
        return mode.showsMentionAllCell ? 1 : 0
    }

    /// Fixed top section: @all
    func isMentionAllSection(_ section: Int) -> Bool {
        return mode.showsMentionAllCell && section == 0
    }

    /// Map the table section index to the actual data group index
    func dataSectionIndex(_ section: Int) -> Int {
        return section - mentionAllSectionOffset
    }
}
