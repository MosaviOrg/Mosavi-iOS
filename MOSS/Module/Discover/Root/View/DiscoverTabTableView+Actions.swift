//
//  DiscoverTabTableView+Actions.swift
//  MOSS
//

import MossKit

extension DiscoverTabTableView {
    func pushToMoments() {
        MMILog("DiscoverTab - pushToMoments")
        MomentsServiceInstance?.pushSquarePage()
    }
}
