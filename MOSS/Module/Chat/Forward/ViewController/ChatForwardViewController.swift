//
//  ChatForwardViewController.swift
//  MOSS
//

import MossClientUI
import Combine
import Foundation
import MossKit
import NXNavigationExtension
import SnapKit
import UIKit

class ChatForwardViewController: BaseViewController {

    // MARK: - Init

    var manager: ChatForwardManager?
    init(data: ForwardSharedData) {
        super.init(nibName: nil, bundle: nil)
        manager = ChatForwardManager(sharedData: data)
        manager?.delegate = self
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorPage
        navigationItem.title = "group_select_member_list_title_add".localized
        navigationItem.leftBarButtonItem = .init(image: .closeBlack24, style: .plain, target: self, action: #selector(closeButtonAction))
    }

    weak var searchServiceResult: SearchServicePresentResult?
    weak var contactServiceResult: ContactServicePresentResult?
    weak var channelServiceResult: ContactServicePresentResult?

    // MARK: - UI

    override func setupSubviews() {
        view.addSubview(tableView)
        navigationController?.view.addSubview(bottomBackView)
        navigationController?.view.addSubview(multiSelectorView)
    }

    override func buildConstaints() {
        let backViewHeight = ChatSelectBottomView.height + SAFE_AREA_INSETS.bottom
        tableView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview().inset(backViewHeight)
        }
        bottomBackView.snp.makeConstraints { make in
            make.left.bottom.right.equalToSuperview()
            make.height.equalTo(backViewHeight)
        }
        multiSelectorView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalToSuperview().inset(SAFE_AREA_INSETS.bottom)
            make.height.equalTo(ChatSelectBottomView.height)
        }
    }

    lazy var tableView: ChatForwardTableView = {
        let tableView = ChatForwardTableView()
        tableView.viewDelegate = self
        tableView.manager = manager
        return tableView
    }()

    lazy var bottomBackView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorSecondarycontainer
        return view
    }()

    lazy var multiSelectorView: ChatSelectBottomView = {
        let view = ChatSelectBottomView()
        view.delegate = self
        return view
    }()
}

extension ChatForwardViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
