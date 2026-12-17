//
//  MomentsFeedRefreshFooter.swift
//  MOSS
//

import MJRefresh
import MossKit
import SnapKit

class MomentsFeedRefreshFooter: MJRefreshAutoNormalFooter {

    override func endRefreshingWithNoMoreData() {
        super.endRefreshingWithNoMoreData()
        showNoMoreDataView()
    }

    func showNoMoreDataView() {
        addSubview(noMoreDataImageView)
        noMoreDataImageView.size = CGSize(width: 80, height: 1)
        noMoreDataImageView.centerX = self.width / 2
        noMoreDataImageView.centerY = self.height / 2
    }

    lazy var noMoreDataImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .momentsNoMoreData
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
}
