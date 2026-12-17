//
//  MomentsDetailViewController.swift
//  MOSS
//

import MossClientUI
import MossClientNet

import MossKit
import SnapKit
import NXNavigationExtension

extension MomentsDetailViewController {
    struct Configuration {
        let postID: String
        var postModel: MomentsPostModel?
    }

    enum PageState {
        case loading
        case empty(String? = nil)
        case success
    }
}

class MomentsDetailViewController: BaseViewController {

    let config: Configuration
    let viewModel: MomentsDetailViewModel
    init(config: Configuration) {
        self.config = config
        self.viewModel = MomentsDetailViewModel(postID: config.postID)
        super.init(nibName: nil, bundle: nil)
        refreshConfigModel()
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func refreshConfigModel() {
        Task { @MainActor in
            pageState = .loading
            guard let postModel = config.postModel else {
                return
            }
            MMILog("MomentsDetailViewController refreshConfigModel success")
            await viewModel.update(with: postModel)
            pageState = .success
        }
    }

    func refreshData() {
        Task { @MainActor in
            do {
                try await viewModel.fetchPostDetail()
                MMILog("MomentsDetailViewController fetchPostDetail success")
                pageState = .success
                listView.refreshDataFinished()
            } catch let error as ApiServiceError {
                MMELog("MomentsDetailViewController fetchPostDetail error is ApiServiceError: \(error)")
                switch error {
                case .notConnected:
                    pageState = .empty("toast_network_error".localized)
                default:
                    pageState = .empty(nil)
                }
            } catch {
                MMELog("MomentsDetailViewController fetchPostDetail error: \(error)")
                pageState = .empty(nil)
            }
        }
    }

    var pageState: PageState = .loading {
        didSet {
            refreshUI()
        }
    }

    func refreshUI() {
        updateMoreButton()
        switch pageState {
        case .loading:
            loadingView.isHidden = false
            emptyView.isHidden = true
            listView.isHidden = true
            inputBactView.isHidden = true
            inputBar.isHidden = true
        case .empty(let text):
            loadingView.isHidden = true
            emptyView.isHidden = false
            emptyView.updateEmptyText(text)
            listView.isHidden = true
            inputBactView.isHidden = true
            inputBar.isHidden = true
            inputBar.removeObservers()
            inputBar.dismiss()
        case .success:
            loadingView.isHidden = true
            emptyView.isHidden = true
            listView.isHidden = false
            listView.reloadData()
            inputBactView.isHidden = false
            inputBar.isHidden = false
        }
    }

    var inputBarHeight = MomentsPostBaseUI.Input.defaultHeight
    var bottomInset: CGFloat {
        return inputBarHeight + inputBar.keyboardHeight + 10.0
    }
    func adjustListViewBottom() {
        guard let nx_navigationBar else { return }
        listView.snp.remakeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview().inset(bottomInset)
        }
    }

    func scrollToBottom(afterDelay: Bool = false) {
        let delay = afterDelay ? 0.25 : 0.0
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self else { return }
            // Scroll the list to the bottom
            listView.tableView.scrollToBottom(animated: true)
        }
    }

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "moments_detail_page_title".localized
        view.backgroundColor = .bgColorContainer
        refreshData()
        addObservers()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        inputBar.viewDidAppear()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        inputBar.viewWillDisappear()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if let postModel = viewModel.postModel {
            postModel.rebuildAttributedText()
            refreshUI()
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(listView)
        view.addSubview(emptyView)
        view.addSubview(loadingView)
        view.addSubview(inputBactView)
        view.addSubview(inputBar)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        listView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview().inset(bottomInset)
        }
        emptyView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
        loadingView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
        inputBactView.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
            make.top.equalTo(inputBar.snp.top)
        }
        inputBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalTo(inputBactView).inset(SAFE_AREA_INSETS.bottom)
            make.height.equalTo(MomentsPostBaseUI.Input.defaultHeight)
        }
    }

    private func updateMoreButton() {
        let shouldShowMoreButton: Bool
        switch pageState {
        case .success:
            shouldShowMoreButton = viewModel.postModel?.isSelf == false
        case .loading, .empty:
            shouldShowMoreButton = false
        }
        let rightBarButtonItem = shouldShowMoreButton ? UIBarButtonItem(customView: moreButton) : nil
        navigationItem.setRightBarButton(rightBarButtonItem, animated: false)
    }

    lazy var listView: MomentsDetailListView = {
        let view = MomentsDetailListView(viewModel: viewModel)
        view.cellDelegate = self
        return view
    }()

    lazy var emptyView: MomentsDetailEmptyView = {
        let view = MomentsDetailEmptyView()
        view.isHidden = true
        return view
    }()

    lazy var loadingView: MomentsDetailLoadingView = {
        let view = MomentsDetailLoadingView()
        return view
    }()

    lazy var inputBactView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorEnter
        view.isHidden = true
        return view
    }()

    lazy var inputBar: MomentsPostInputBar = {
        let bar = MomentsPostInputBar()
        bar.keyboardOffset = -SAFE_AREA_INSETS.bottom
        bar.delegate = self
        return bar
    }()

    lazy var moreButton: CustomButton = {
        let button = CustomButton()
        button.image = .moreBlack24
        button.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        button.addTarget(self, action: #selector(moreButtonAction), for: .touchUpInside)
        return button
    }()
}

extension MomentsDetailViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
