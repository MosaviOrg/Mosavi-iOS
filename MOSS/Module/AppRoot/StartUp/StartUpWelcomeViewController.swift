//
//  StartUpWelcomeViewController.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import FSPagerView
import SwiftUI
import MossKit

private let ButtonHeight = 40.0
private let ButtonPadding = 20.0

/// App startUp welcome vc
class StartUpWelcomeViewController: BaseViewController {

    // MARK: Lefe cycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .bgColorContainer
        loadWelcomeItems()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.userInterfaceStyle == .dark {
            pagerControl.setFillColor(.white, for: .selected)
        } else {
            pagerControl.setFillColor(.black, for: .selected)
        }
    }
    
    override func setupSubviews() {
        view.addSubview(welcomeImageView)
        view.addSubview(pagerView)
        view.addSubview(pagerControl)
        view.addSubview(loginButton)
        view.addSubview(signUpButton)
    }

    override func buildConstaints() {
        welcomeImageView.snp.makeConstraints { make in
            make.width.height.equalTo(280)
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top + 80)
        }
        loginButton.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-SAFE_AREA_INSETS.bottom - 24)
            make.left.equalToSuperview().offset(ButtonPadding)
            make.right.equalTo(signUpButton.snp.left).offset(-ButtonPadding)
            make.height.equalTo(ButtonHeight)
        }
        signUpButton.snp.makeConstraints { make in
            make.bottom.equalTo(loginButton)
            make.right.equalToSuperview().offset(-ButtonPadding)
            make.width.equalTo(loginButton)
            make.height.equalTo(ButtonHeight)
        }
        pagerControl.snp.makeConstraints { make in
            make.width.equalToSuperview()
            make.height.equalTo(16)
            make.bottom.equalTo(loginButton.snp.top).offset(-ButtonPadding)
        }
        pagerView.snp.makeConstraints { make in
            if SAFE_AREA_INSETS.bottom > 0 {
                make.height.equalTo(360)
            } else {
                make.height.equalTo(300)
            }
            make.left.bottom.right.equalToSuperview()
        }
    }
    
    // MARK: PagerView
    
    var welcomeItems: [WelcomeInfo]?
    func loadWelcomeItems() {
        guard let url = Bundle.main.url(forResource: "welcome_info", withExtension: "plist") else {
            return
        }
        do {
            let data = try Data(contentsOf: url)
            let decoder = PropertyListDecoder()
            let items = try decoder.decode([WelcomeInfo].self, from: data)
            welcomeItems = items
            pagerView.reloadData()
            pagerControl.numberOfPages = items.count
        } catch {
            APPELog("loadWelcomeItems error: \(error)")
        }
    }

    // MARK: Subview

    lazy var welcomeImageView: UIImageView = {
        return UIImageView(image: .appWelcome)
    }()

    lazy var pagerView: FSPagerView = {
        let pagerView = FSPagerView()
        pagerView.automaticSlidingInterval = 5.0
        pagerView.dataSource = self
        pagerView.delegate = self
        pagerView.register(WelcomePagerCell.self, forCellWithReuseIdentifier: pagerCellIdentifier())
        return pagerView
    }()

    lazy var pagerControl: FSPageControl = {
        let pagerControl = FSPageControl()
        pagerControl.setFillColor(.gray6, for: .normal)
        if UITraitCollection.current.userInterfaceStyle == .dark {
            pagerControl.setFillColor(.white, for: .selected)
        } else {
            pagerControl.setFillColor(.black, for: .selected)
        }
        return pagerControl
    }()
    
    lazy var signUpButton: CustomButton = {
        let button = CustomButton()
        button.titleText = "landing_page_button_sign_up".localized
        button.titleFont = UIFont.pingFangMedium(ofSize: .titleMedium)
        button.titleColor = .white
        button.backgroundColor = .brand7
        button.cornerRadius = 2.0
        button.addActionBlock { _ in
            AccountServiceInstance()?.presentSignUpVC()
        }
        return button
    }()

    lazy var loginButton: CustomButton = {
        let button = CustomButton()
        button.titleText = "landing_page_button_sign_in".localized
        button.titleFont = UIFont.pingFangMedium(ofSize: .titleMedium)
        button.titleColor = .brand7
        button.backgroundColor = .bgColorSecondarycontainer
        button.cornerRadius = 2.0
        button.addActionBlock { _ in
            AccountServiceInstance()?.presentLoginVC()
        }
        return button
    }()
}

// MARK: - Extension
extension StartUpWelcomeViewController: FSPagerViewDataSource, FSPagerViewDelegate {
    func pagerCellIdentifier() -> String {
        return String(describing: WelcomePagerCell.self)
    }

    func numberOfItems(in pagerView: FSPagerView) -> Int {
        return welcomeItems?.count ?? 0
    }

    func pagerView(_ pagerView: FSPagerView, cellForItemAt index: Int) -> FSPagerViewCell {
        let cell = pagerView.dequeueReusableCell(withReuseIdentifier: pagerCellIdentifier(), at: index)
        guard let cell = cell as? WelcomePagerCell else { return cell }
        
        let info = welcomeItems?[index]
        cell.refreshInfo(info: info)
        return cell
    }

    func pagerView(_ pagerView: FSPagerView, didEndDisplaying cell: FSPagerViewCell, forItemAt index: Int) {
        if let pagerCell = cell as? WelcomePagerCell {
            pagerCell.didEndDisplaying()
        }
    }

    func pagerView(_ pagerView: FSPagerView, willDisplay cell: FSPagerViewCell, forItemAt index: Int) {
        if let pagerCell = cell as? WelcomePagerCell {
            pagerCell.willDisplay()
        }
    }

    func pagerViewWillEndDragging(_ pagerView: FSPagerView, targetIndex: Int) {
        pagerControl.currentPage = targetIndex
    }

    func pagerViewDidEndScrollAnimation(_ pagerView: FSPagerView) {
        pagerControl.currentPage = pagerView.currentIndex
    }
}

extension StartUpWelcomeViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return nil
    }
}
