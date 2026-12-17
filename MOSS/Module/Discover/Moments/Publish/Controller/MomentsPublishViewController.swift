//
//  MomentsPublishViewController.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import NXNavigationExtension

class MomentsPublishViewController: BaseViewController, MomentsPublishViewModelDelegate {

    let enterFrom: PublishEnterFrom
    let initDraft: MomentsDraftModel?
    let viewModel = MomentsPublishViewModel()
    init(enterFrom: PublishEnterFrom, initDraft: MomentsDraftModel?) {
        self.initDraft = initDraft
        self.enterFrom = enterFrom
        super.init(nibName: nil, bundle: nil)
        self.modalPresentationStyle = .fullScreen
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var isPublish = false
    /// Page deinit callback; the Bool indicates whether the user tapped publish
    var deinitBlock: ((Bool) -> Void)?
    deinit {
        deinitBlock?(isPublish)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorContainer
        Task { @MainActor in
            await loadInitDraft()
        }
    }

    func loadInitDraft() async {
        guard let initDraft else {
            viewModel.delegate = self
            return
        }
        await viewModel.loadDraft(initDraft)
        navigationBar.disableDoneButton = !viewModel.enablePublish
        listView.reloadData()
        viewModel.delegate = self
    }

    let throttler = Throttler(interval: 0.5)

    func viewModelDidUpdate(_ viewModel: MomentsPublishViewModel) {
        DispatchQueue.main.async { [weak self] in
            self?.navigationBar.disableDoneButton = !viewModel.enablePublish
        }
        throttler.throttle { [weak self] in
            self?.saveDraft()
        }
    }

    func saveDraft() {
        let draft = viewModel.transformDraft()
        MomentsPublishService.saveDraft(draft)
    }

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(navigationBar)
        view.addSubview(listView)
    }

    override func buildConstaints() {
        navigationBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.height.equalTo(NAVI_BAR_HEIGHT)
        }
        listView.snp.makeConstraints { make in
            make.top.equalTo(navigationBar.snp.bottom)
            make.left.right.bottom.equalToSuperview()
        }
    }

    lazy var navigationBar: NavigationBar = {
        let bar = NavigationBar()
        bar.cancelButton.addActionBlock { [weak self] _ in
            self?.cancel()
        }
        bar.doneButton.titleText = "moments_compose_post_create_btn".localized
        bar.doneButton.addActionBlock { [weak self] _ in
            self?.publish()
        }
        return bar
    }()

    lazy var listView: MomentsPublishListView = {
        let view = MomentsPublishListView(viewModel: viewModel)
        view.delegate = self
        return view
    }()
}

extension MomentsPublishViewController {
    override var nx_translucentNavigationBar: Bool {
        return true
    }
}
