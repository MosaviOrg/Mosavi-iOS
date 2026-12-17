//
//  MomentsSquareViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import MossKit
import SnapKit

class MomentsSquareViewController: MomentsFeedViewController {

    /// Records the time the page was popped off the page stack, used to reuse the page within 3 minutes
    var lastPopVCTime: TimeInterval = 0

    override var source: MomentsPostSource {
        return .square
    }

    override var rightBarButtonItem: UIBarButtonItem? {
        return makeRightNavigationBarButtonItem([cameraItem])
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addObservers()
    }

    override func cameraButtonTapped() {
        super.cameraButtonTapped()
        momentsPublishService?.startPublish(enterFrom: .square)
    }

    /// Called when tapping the status bar to scroll to the top; refreshes the list
    func scrollViewShouldScrollToTop(_ scrollView: UIScrollView) -> Bool {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self else { return }
            refreshData(delayReturn: true)
            refreshView.beginRefreshing()
        }

        return true
    }

    // MARK: - Observers
    private func addObservers() {
        // App language changed, refresh list
        NotificationCenter.default.addObserver(self, selector: #selector(appLanguageDidChanged), name: AppLanguageDidChangedNotification, object: nil)
    }

    @objc private func appLanguageDidChanged() {
        reloadData()
    }
}
