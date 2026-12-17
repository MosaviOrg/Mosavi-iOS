//
//  QRCodeScanViewController.swift
//  MOSS
//

import MossClientUI
import MossClientCore
import UIKit
import SnapKit
import NXNavigationExtension
import MossKit

class QRCodeScanViewController: BaseViewController {

    let config: QRCodeScanConfiguration
    init(config: QRCodeScanConfiguration) {
        self.config = config
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        MSLogger.info("QRCodeScanViewController deinit")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .black
        setupQRScanner()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        addAppStatusObserver()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        beginScanAnimation()
        startRunning()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        removeAppStatusObserver()
        endScanAnimation()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        stopRunning()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateActionButtonClipping()
    }

    override func setupSubviews() {
        view.addSubview(qrScannerView)
        view.addSubview(noAuthView)
        view.addSubview(qrcodeButton)
        view.addSubview(albumButton)
    }

    override func buildConstaints() {
        qrcodeButton.imageView?.snp.makeConstraints({ make in
            make.left.equalTo(view).offset(QRCodeBaseUI.Scan.imageLROffset)
        })
        qrcodeButton.titleLabel?.snp.makeConstraints({ make in
            make.centerX.equalTo(qrcodeButton.imageView!)
            make.top.equalTo(qrcodeButton.imageView!.snp.bottom).offset(QRCodeBaseUI.Scan.titleTopOffset)
        })
        qrcodeButton.snp.makeConstraints { make in
            if let titleLabel = qrcodeButton.titleLabel {
                make.left.equalTo(titleLabel)
                make.right.equalTo(titleLabel)
            }
            make.bottom.equalToSuperview().inset(SAFE_AREA_INSETS.bottom + QRCodeBaseUI.Scan.buttonBottomOffset)
        }
        albumButton.imageView?.snp.makeConstraints({ make in
            make.right.equalTo(view).inset(QRCodeBaseUI.Scan.imageLROffset)
        })
        albumButton.titleLabel?.snp.makeConstraints({ make in
            make.centerX.equalTo(albumButton.imageView!)
            make.top.equalTo(albumButton.imageView!.snp.bottom).offset(QRCodeBaseUI.Scan.titleTopOffset)
        })
        albumButton.snp.makeConstraints { make in
            if let titleLabel = albumButton.titleLabel {
                make.right.equalTo(titleLabel)
                make.left.equalTo(titleLabel)
            }
            make.bottom.equalTo(qrcodeButton)
        }
    }

    private func updateActionButtonClipping() {
        // UIButton.Configuration creates an internal content view, which on iOS 26 may re-enable clipping after layout.
        qrcodeButton.disableQRCodeActionButtonClipping()
        albumButton.disableQRCodeActionButtonClipping()
    }

    // MARK: Album
    private var albumManager: AlbumManager?
    func openAlbum() {
        var configuration = AlbumManagerConfiguration()
        configuration.fromViewController = self
        configuration.allowsEditing = false
        configuration.finishBlock = { [weak self] image, _ in
            self?.albumManager = nil
            image?.readQRCode(completion: { [weak self] code in
                self?.handleQRCodeResult(with: code)
            })
        }
        let manager = AlbumManager.default(configuration: configuration)
        self.albumManager = manager
        manager.presentPHPicker()
    }

    // MARK: Animate Layer
    private func beginScanAnimation() {
        let layerHeight = 160.0
        qrScannerView.layer.addSublayer(scannerLayer)
        scannerLayer.frame = .init(x: 0, y: -layerHeight, width: view.width, height: layerHeight)
        let positionAnimation = CABasicAnimation(keyPath: "position.y")
        positionAnimation.fromValue = -layerHeight / 2
        positionAnimation.toValue = view.height + layerHeight / 2
        positionAnimation.duration = 10.0
        positionAnimation.repeatCount = .infinity
        scannerLayer.add(positionAnimation, forKey: "positionAnimation")
    }

    private func endScanAnimation() {
        scannerLayer.removeAllAnimations()
        scannerLayer.removeFromSuperlayer()
    }

    // MARK: Subviews
    lazy var qrScannerView: QRScannerView = {
        return QRScannerView()
    }()
    lazy var scannerLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor.clear.cgColor,
            UIColor.brand7.withAlphaComponent(0.6).cgColor
        ]
        layer.locations = [0, 1]
        layer.startPoint = .init(x: 0.5, y: 0.0)
        layer.endPoint = .init(x: 0.5, y: 1.0)
        return layer
    }()
    lazy var noAuthView: QRScannerNoAuthView = {
        let view = QRScannerNoAuthView(frame: view.bounds)
        view.isHidden = true
        return view
    }()
    lazy var qrcodeButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.contentInsets = .zero
        config.imagePlacement = .top
        config.imagePadding = 4.0
        config.image = .scanQrcode44
        config.attributedTitle = AttributedString("scan_qr_code_switch_to_share_button".localized, attributes: buttonAttributes)
        let button = UIButton(configuration: config)
        button.titleLabel?.textAlignment = .center
        button.isHidden = self.config.hideMyQRCode
        button.layer.masksToBounds = false
        button.addTarget(self, action: #selector(qrcodeButtonAction), for: .touchUpInside)
        return button
    }()
    lazy var albumButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.contentInsets = .zero
        config.imagePlacement = .top
        config.imagePadding = 4.0
        config.image = .album44
        config.attributedTitle = AttributedString("scan_qr_code_from_album".localized, attributes: buttonAttributes)
        let button = UIButton(configuration: config)
        button.titleLabel?.textAlignment = .center
        button.layer.masksToBounds = false
        button.addTarget(self, action: #selector(albumButtonAction), for: .touchUpInside)
        return button
    }()
    lazy var buttonAttributes: AttributeContainer = {
        return AttributeContainer([
            NSAttributedString.Key.font: UIFont.pingFangSemibold(ofSize: .titleSmall),
            NSAttributedString.Key.foregroundColor: UIColor.white
        ])
    }()
}

extension QRCodeScanViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .clear
    }
    // Use white back icon
    override var nx_backButtonCustomView: UIView? {
        return CustomButton(image: .backWhite24)
    }
}

private extension UIView {
    func disableQRCodeActionButtonClipping() {
        clipsToBounds = false
        layer.masksToBounds = false
        subviews.forEach { subview in
            subview.disableQRCodeActionButtonClipping()
        }
    }
}
