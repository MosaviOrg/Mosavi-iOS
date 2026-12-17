//
//  SettingsFeedbackViewController.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import MossNostrKit
import UITextView_Placeholder
import MossClientNet

class SettingsFeedbackViewController: BaseViewController {
    var selectedImage: UIImage?
    var selectedFileURL: URL?
    var sheetVC: PhotoSelectSheetViewController?

    var inputText: String = "" {
        didSet {
            if service.isValidFeedback(inputText) {
                self.navigationBar.doneButton.alpha = 1.0
            } else {
                self.navigationBar.doneButton.alpha = 0.3
            }
        }
    }

    let service = FeedbackService()

    let keyPair: KeyPair
    init?(keyPair: KeyPair? = nil) {
        if let keyPair {
            self.keyPair = keyPair
            super.init(nibName: nil, bundle: nil)
        } else if let keyPair = AccountServiceInstance()?.keyPair {
            self.keyPair = keyPair
            super.init(nibName: nil, bundle: nil)
        } else {
            return nil
        }
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorContainer
        // Hide the default navigation bar
        navigationController?.setNavigationBarHidden(true, animated: false)
    }

    override func setupSubviews() {
        view.addSubview(navigationBar)
        view.addSubview(textView)
        view.addSubview(thumbnailView)
        view.addSubview(closeButton)
        view.addSubview(addButton)
    }

    override func buildConstaints() {
        navigationBar.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
            make.height.equalTo(NAVI_BAR_HEIGHT)
        }
        textView.snp.makeConstraints { make in
            make.top.equalTo(navigationBar.snp.bottom).offset(8)
            make.left.equalToSuperview().offset(16)
            make.right.equalToSuperview().offset(-16)
            make.height.equalTo(240)
        }
        thumbnailView.snp.makeConstraints { make in
            make.width.height.equalTo(80)
            make.top.equalTo(textView.snp.bottom).offset(30)
            make.left.equalToSuperview().offset(16)
        }
        closeButton.snp.makeConstraints { make in
            make.width.height.equalTo(20)
            make.bottom.equalTo(thumbnailView.snp.bottom).offset(-2)
            make.right.equalTo(thumbnailView.snp.right).offset(-2)
        }
        addButton.snp.makeConstraints { make in
            make.top.equalTo(textView.snp.bottom).offset(30)
            make.left.equalToSuperview().offset(16)
        }
    }

    // MARK: Subview
    lazy var navigationBar: NavigationBar = {
        let bar = NavigationBar()
        bar.title = "settings_feedback".localized
        bar.cancelButton.addActionBlock { [weak self] _ in
            self?.dismiss()
        }
        bar.doneButton.addTarget(self, action: #selector(sendButtonTapped), for: .touchUpInside)
        bar.doneButton.alpha = 0.3
        bar.doneButton.titleText = "universal_send_button".localized
        return bar
    }()

    lazy var textView: UITextView = {
        let textView = UITextView()
        textView.layer.cornerRadius = 6.0
        textView.backgroundColor = .bgColorSecondarycontainer
        textView.textContainerInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        textView.font = UIFont.pingFangRegular(ofSize: 14)
        textView.textColor = .textColorPrimary
        textView.delegate = self
        textView.placeholder = "settings_feedback_input_sug".localized
        return textView
    }()

    lazy var thumbnailView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .lightGray
        imageView.isUserInteractionEnabled = true
        imageView.layer.cornerRadius = 4.0
        imageView.layer.masksToBounds = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(thumbnailTapped))
        imageView.addGestureRecognizer(tapGesture)
        imageView.isHidden = true
        return imageView
    }()

    lazy var closeButton: UIImageView = {
        let imageView = UIImageView()
        imageView.image = .groupMemberDelete10
        imageView.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(closeThumbnail))
        imageView.addGestureRecognizer(tapGesture)
        imageView.isHidden = true
        return imageView
    }()

    lazy var addButton: CustomButton = {
        let button = CustomButton()
        button.image = .addFeedbackAsset
        button.addActionBlock { [weak self] _ in
            self?.openAlbum()
        }
        return button
    }()

    // MARK: Functions

    @objc func closeThumbnail() {
        thumbnailView.isHidden = true
        closeButton.isHidden = true
        addButton.isHidden = false
        selectedImage = nil
        selectedFileURL = nil
    }

    @objc func thumbnailTapped() {
        if let image = selectedImage {
            showFullScreenImage(image)
        } else if let videoURL = selectedFileURL {
            showFullScreenVideo(videoURL)
        }
    }

    @objc func sendButtonTapped() {
        guard NetworkTool.isReachability(showToast: true) else {
            return
        }

        if service.isValidFeedback(inputText) {
            Task {
                await sendFeedback()
            }
        }
    }
}
