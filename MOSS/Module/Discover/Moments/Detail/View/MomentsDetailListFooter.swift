//
//  MomentsDetailListFooter.swift
//  MOSS
//

import MJRefresh
import SnapKit

class MomentsDetailListFooter: MJRefreshAutoNormalFooter {

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupBackView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func beginRefreshing() {
        super.beginRefreshing()
        backView.isHidden = false
    }

    override func endRefreshing() {
        super.endRefreshing()
        backView.isHidden = true
    }

    func setupBackView() {
        addSubview(backView)
        sendSubviewToBack(backView)
        backView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.left.right.equalToSuperview().inset(12)
            make.bottom.equalToSuperview()
        }
    }

    lazy var backView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorBottomBackground
        view.isHidden = true
        return view
    }()
}
