//
//  ChannelQRCodeViewController.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import MossClientDB
import Foundation
import SnapKit
import MossKit

final class ChannelQRCodeViewController: BaseViewController {
    let channelId: String
    init(channelId: String) {
        self.channelId = channelId
        super.init(nibName: nil, bundle: nil)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var channelMetadata: ChannelMetadataEntity?
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "channel_profile_qr_code_entry_label".localized
        view.backgroundColor = .bgColorContainer
        channelMetadata = ChannelMetadataOpr.shared.find(id: channelId)
        qrcodeContainer.updateUI(metadata: channelMetadata)
    }

    override func setupSubviews() {
        view.addSubview(qrcodeContainer)
        view.addSubview(qrcodeBottomBar)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        qrcodeBottomBar.size = .init(width: qrcodeBottomBar.bottomBarWidth, height: 24)
        qrcodeBottomBar.bottom = view.bottom - SAFE_AREA_INSETS.bottom - 24
        qrcodeBottomBar.centerX = view.centerX
    }

    override func buildConstaints() {
        qrcodeContainer.snp.makeConstraints { make in
            if UIDevice.isMac {
                make.width.equalTo(400)
                make.height.equalTo(qrcodeContainer.snp.width).multipliedBy(1.75)
                make.center.equalToSuperview()
            } else {
                make.horizontalEdges.equalToSuperview().inset(QRCodeBaseUI.LRPadding)
                make.height.equalTo(qrcodeContainer.snp.width).multipliedBy(1.75)
                make.centerY.equalToSuperview()
            }
        }
    }

    // MARK: - Action

    @objc
    private func scanButtonAction() {
        if ChatCallServiceInstance.checkInCalling() == true {
            return
        }
        let config = QRCodeScanConfiguration(scene: .chat)
        QRCodeServiceInstance()?.showQRCodeScan(config: config)
    }

    @objc
    private func saveImageButtonAction() {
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

    lazy var qrcodeContainer: ChannelQRCodeContainer = {
        let view = ChannelQRCodeContainer()
        return view
    }()

    lazy var qrcodeBottomBar: QRCodeBottomBar = {
        let bottomBar = QRCodeBottomBar()
        bottomBar.leftButton.addTarget(self, action: #selector(scanButtonAction), for: .touchUpInside)
        bottomBar.rightButton.addTarget(self, action: #selector(saveImageButtonAction), for: .touchUpInside)
        return bottomBar
    }()
}

extension ChannelQRCodeViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorContainer
    }
}
