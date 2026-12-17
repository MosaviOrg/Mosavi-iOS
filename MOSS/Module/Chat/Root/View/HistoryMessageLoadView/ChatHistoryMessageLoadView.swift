//
//  ChatHistoryMessageLoadView.swift
//  MOSS
//

import MossClientUI
import Combine
import SnapKit

protocol ChatHistoryMessageLoadViewDelegate: AnyObject {
    func didRetry()
    func didCloseFailedView()
}

class ChatHistoryMessageLoadView: BaseView {
    private var heightConstraint: Constraint?

    weak var delegate: ChatHistoryMessageLoadViewDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MAKE: - view
    func refreshUI(historyMessageTaskStatus status: FetchHistoryMessageManager.TaskStatus) {
        switch status {
        case .completed:
            // Hide the loading view
            hideAllViews()
        case .failed:
            // Hide the loading view and show the retry prompt
            showFailedView()
        case .pending:
            // Show the loading view
            showLoadingView()
        }
    }

    func showLoadingView() {
        hideFailedView()

        addSubview(loadingView)
        heightConstraint?.deactivate()
        loadingView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalToSuperview().offset(-8)
        }
        loadingView.startAnimating()
    }

    func showFailedView() {
        hideLoadingView()

        addSubview(failedView)
        heightConstraint?.deactivate()
        failedView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview()
            make.bottom.equalToSuperview().offset(-8)
        }
    }

    func hideFailedView() {
        failedView.removeFromSuperview()
        heightConstraint?.activate()
    }

    func hideLoadingView() {
        loadingView.stopAnimating()
        loadingView.removeFromSuperview()
        heightConstraint?.activate()
    }

    func hideAllViews() {
        hideLoadingView()
        hideFailedView()
    }

    override func buildConstraints() {
        self.snp.makeConstraints { make in
            self.heightConstraint = make.height.equalTo(0).constraint
        }
    }

    lazy var loadingView: ChatHistoryMessageLoadingView = {
        let view = ChatHistoryMessageLoadingView()
        return view
    }()

    lazy var failedView: ChatHistoryMessageLoadFailedView = {
        let view = ChatHistoryMessageLoadFailedView()
        view.retryButtonTapped = { [weak self] in
            self?.retryAction()
        }
        view.closeButtonTapped = { [weak self] in
            self?.closeAction()
        }
        return view
    }()
}
