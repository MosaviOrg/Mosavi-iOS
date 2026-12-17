//
//  DiscoverRootViewController+Observer.swift
//  MOSS
//

import MossClientCore

extension DiscoverRootViewController: AppStatusListenerDelegate {
    func appDidBecomeActive() {
        reloadData()
    }
}

extension DiscoverRootViewController {

    func addObserver() {
        appStatusListener.addDelegate(self)
        // App language changed, refresh UI
        NotificationCenter.default.addObserver(self, selector: #selector(appLanguageDidChanged), name: AppLanguageDidChangedNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(momentsInteractionDidUpdate(_:)), name: .momentsInteractionDidUpdate, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(momentsNewPostDidUpdate(_:)), name: .momentsNewPostDidUpdate, object: nil)
    }

    @objc func appLanguageDidChanged() {
        navigationItem.title = "discover_tab_name".localized
        tableView.reloadData()
    }

    /// Interaction messages updated
    @objc func momentsInteractionDidUpdate(_ notification: Notification) {
        reloadData()
    }

    /// New post published
    @objc func momentsNewPostDidUpdate(_ notification: Notification) {
        reloadData()
    }
}
