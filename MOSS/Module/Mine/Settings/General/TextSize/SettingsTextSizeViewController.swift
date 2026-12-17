//
//  SettingsTextSizeViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MossKit

class SettingsTextSizeViewController: BaseViewController {

    private var viewModel = TextSizeViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorPage
        bottomBar.sizeToken = viewModel.sizeToken
        container.sizeToken = viewModel.sizeToken
    }

    override func setupSubviews() {
        view.addSubview(navigationBar)
        view.addSubview(container)
        view.addSubview(bottomBar)
    }
    
    override func buildConstaints() {
        navigationBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.height.equalTo(NAVI_BAR_HEIGHT)
        }
        bottomBar.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
            make.height.equalTo(TextSizeBottomBar.BarHeight + SAFE_AREA_INSETS.bottom)
        }
        container.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalTo(bottomBar.snp.top)
        }
    }
    
    // MARK: Action
    @objc private func cancelButtonAction() {
        resetTextSizeToken()
        self.dismiss(animated: true)
    }
    
    @objc private func doneButtonAction() {
        self.dismiss(animated: true)
    }
    
    private func setupTextSizeToken(sizeToken: TextSizeToken) {
        SettingsServiceInstance.appTextSize = CGFloat(sizeToken.rawValue)
    }

    private func resetTextSizeToken() {
        SettingsServiceInstance.appTextSize = CGFloat(viewModel.sizeToken.rawValue)
    }

    // MARK: Subview
    lazy var navigationBar: NavigationBar = {
        let bar = NavigationBar()
        bar.title = "settings_text_size_title".localized
        bar.cancelButton.addTarget(self, action: #selector(cancelButtonAction), for: .touchUpInside)
        bar.doneButton.addTarget(self, action: #selector(doneButtonAction), for: .touchUpInside)
        return bar
    }()
    lazy var container: TextSizeContainer = {
        let container = TextSizeContainer()
        return container
    }()
    lazy var bottomBar: TextSizeBottomBar = {
        let bottomBar = TextSizeBottomBar()
        bottomBar.sizeChangedBlock = { [weak self] sizeToken in
            guard let self else { return }
            setupTextSizeToken(sizeToken: sizeToken)
            container.sizeToken = sizeToken
        }
        return bottomBar
    }()
}
