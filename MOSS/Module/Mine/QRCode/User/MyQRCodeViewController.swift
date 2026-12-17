//
//  MyQRCodeViewController.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import UIKit
import SnapKit
import MossKit

class MyQRCodeViewController: BaseViewController {

    let userAccount: UserAccount
    init(userAccount: UserAccount) {
        self.userAccount = userAccount
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorContainer
        updateMetadata()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        qrcodeBottomBar.size = .init(width: qrcodeBottomBar.bottomBarWidth, height: 24)
        qrcodeBottomBar.bottom = view.bottom - SAFE_AREA_INSETS.bottom - 24
        qrcodeBottomBar.centerX = view.centerX
    }
    
    override func setupSubviews() {
        guard let nx_navigationBar = nx_navigationBar else { return }
        nx_navigationBar.contentView.addSubview(moreButton)
        view.addSubview(qrcodeContainer)
        view.addSubview(qrcodeBottomBar)
    }
    
    override func buildConstaints() {
        moreButton.snp.makeConstraints { make in
            make.width.height.equalTo(24)
            make.centerY.equalToSuperview()
            make.right.equalToSuperview().inset(16)
        }
        qrcodeContainer.snp.makeConstraints { make in
            if UIDevice.isMac {
                make.width.equalTo(400)
                make.height.equalTo(qrcodeContainer.snp.width).multipliedBy(1.5)
                make.center.equalToSuperview()
            } else {
                make.horizontalEdges.equalToSuperview().inset(QRCodeBaseUI.LRPadding)
                make.height.equalTo(qrcodeContainer.snp.width).multipliedBy(1.5)
                make.centerY.equalToSuperview().offset(-16)
            }
        }
    }
    
    private func updateMetadata() {
        qrcodeContainer.updateUI(account: userAccount)
    }
    
    // MARK: Action
    @objc private func moreButtonAction() {
        
    }
    
    @objc private func scanButtonAction() {
        if ChatCallServiceInstance.checkInCalling() == true {
            return
        }
        if let navigationController = navigationController {
            if let qrCodeScanVC = navigationController.viewControllers
                .first(where: { $0 is QRCodeScanViewController }) {
                navigationController.popToViewController(qrCodeScanVC, animated: true)
            } else {
                let config = QRCodeScanConfiguration(scene: .chat)
                QRCodeServiceInstance()?.showQRCodeScan(config: config)
            }
        }
    }
    
    @objc private func saveImageButtonAction() {
        if let qrcodeSnapshot = qrcodeContainer.snapshotImage() {
            let topVC = Responder.topViewController
            UIImage.saveImageToPhotosAlbum(image: qrcodeSnapshot) { [weak self] success, error in
                guard self != nil else { return }
                if success == false || error != nil {
                    MSAlert.showSaveFailedToast(from: topVC)
                    MSLogger.error("qrcodeSnapshot saveImageToPhotosAlbum error: \(String(describing: error))")
                } else {
                    MSAlert.showSaveSuccessToast(from: topVC)
                }
            }
        }
    }
    
    // MARK: Subviews
    lazy var moreButton: UIButton = {
        let button = UIButton(type: .custom)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setImage(.moreBlack24, for: .normal)
        button.isHidden = true
        button.hitTestEdgeInsets = .init(top: -8, left: -8, bottom: -8, right: -8)
        button.addTarget(self, action: #selector(moreButtonAction), for: .touchUpInside)
        return button
    }()
    lazy var qrcodeContainer: QRCodeContainer = {
        let view = QRCodeContainer()
//        view.layer.borderColor = UIColor.black100.cgColor
//        view.layer.borderWidth = 1.0
        return view
    }()
    lazy var qrcodeBottomBar: QRCodeBottomBar = {
        let bottomBar = QRCodeBottomBar()
        bottomBar.leftButton.addTarget(self, action: #selector(scanButtonAction), for: .touchUpInside)
        bottomBar.rightButton.addTarget(self, action: #selector(saveImageButtonAction), for: .touchUpInside)
        return bottomBar
    }()
}

extension MyQRCodeViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorContainer
    }
}
