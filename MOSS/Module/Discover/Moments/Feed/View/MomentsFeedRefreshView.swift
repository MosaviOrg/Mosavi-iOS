//
//  MomentsFeedRefreshView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import Lottie

class MomentsFeedRefreshView: BaseView {

    enum State {
        case idle       // case idle       // Idle
        case pulling    // case pulling    // Pulling down: shown but not yet released
        case refreshing // case refreshing // Pull finished: shown and released; refresh triggered
    }

    private let LeftPadding: CGFloat = 15.0
    private let BottomPadding: CGFloat = 75.0
    private let LoadingHeight: CGFloat = 40.0

    private(set) var state: State = .idle {
        didSet {
            switch state {
            case .idle:
                loadView.isHidden = true
                loadView.stop()
            case .pulling:
                loadView.isHidden = false
                loadView.stop()
            case .refreshing:
                loadView.isHidden = false
                loadView.play()
            }
        }
    }

    // MARK: - Public

    var refreshingAction: (() -> Void)?

    func addToSuperview(_ superview: UIView) {
        if self.superview != nil {
            return
        }
        superview.addSubview(self)
        self.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(LeftPadding)
            make.bottom.equalToSuperview().inset(BottomPadding)
            make.width.height.equalTo(LoadingHeight)
        }
    }

    private let refreshThreshold: CGFloat = -(SAFE_AREA_INSETS.top + NAVI_BAR_HEIGHT)
    /// Called while pulling down; passes the current contentOffset.y
    func update(with contentOffsetY: CGFloat) {
        guard state != .refreshing else {
            return
        }
        if contentOffsetY <= refreshThreshold {
            // Pull distance exceeds the threshold; enter the pulling state and show the loading view
            state = .pulling
        } else {
            // Pull distance is below the threshold; stay idle and hide the loading view
            state = .idle
        }
    }

    /// Called on release; passes the current contentOffset.y
    func end(with contentOffsetY: CGFloat) {
        // Already refreshing; avoid triggering again
        guard state != .refreshing else {
            return
        }
        if contentOffsetY <= refreshThreshold {
            // Pull distance exceeds the threshold; trigger refresh
            state = .refreshing
            refreshingAction?()
        } else {
            // Refresh threshold not reached; restore the initial state
            state = .idle
        }
    }

    /// Forces a refresh to start, typically used to auto-refresh on entering the page
    func beginRefreshing() {
        guard state != .refreshing else {
            return
        }
        state = .refreshing
    }

    /// Called when the list refresh API returns, to end refreshing
    func endRefreshing() {
        guard state == .refreshing else {
            return
        }
        state = .idle
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(loadView)
    }

    override func buildConstraints() {
        loadView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private lazy var loadView: LottieAnimationView = {
        let filePath: String! = Bundle.main.path(forResource: "resource_loading", ofType: "json")
        let view = LottieAnimationView(filePath: filePath)
        view.loopMode = .loop
        view.contentMode = .scaleAspectFit
        view.isHidden = true
        return view
    }()
}
