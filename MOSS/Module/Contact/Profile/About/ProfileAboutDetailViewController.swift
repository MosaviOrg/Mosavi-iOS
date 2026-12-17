//
//  ProfileAboutDetailViewController.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import UIKit
import SnapKit

class ProfileAboutDetailViewController: BaseViewController {

    let userEntity: UserMetadataEntity?
    init(userEntity: UserMetadataEntity?) {
        self.userEntity = userEntity
        super.init(nibName: nil, bundle: nil)
    }

    private init() {
        fatalError("init() has not been implemented")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .bgColorPage
        navigationItem.title = "description_title".localized
        updateUI()
    }

    let contentLROffset = 16.0
    let textOffset = 10.0
    private func updateUI() {
        if let about = userEntity?.about {
            textView.text = about
            let width = self.view.width - contentLROffset * 2.0
            let size = CGSize(width: width, height: CGFloat.greatestFiniteMagnitude)
            let newSize = textView.sizeThatFits(size)
            textView.size = CGSize(width: width, height: newSize.height)
            textView.top = contentLROffset / 2.0
            textView.left = contentLROffset
            scrollView.contentSize = CGSize(width: self.view.width, height: newSize.height)
        }
    }

    // MARK: UI
    override func setupSubviews() {
        view.addSubview(scrollView)
        scrollView.addSubview(textView)
    }

    override func buildConstaints() {
        guard let nx_navigationBar else { return }
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(nx_navigationBar.snp.bottom)
            make.left.bottom.right.equalToSuperview()
        }
    }

    lazy var scrollView: UIScrollView = {
        let view = UIScrollView()
        view.backgroundColor = .bgColorPage
        view.alwaysBounceVertical = true
        return view
    }()
    lazy var textView: UITextView = {
        let textView = UITextView()
        textView.layer.cornerRadius = 6.0
        textView.backgroundColor = .bgColorContainer
        textView.textContainerInset = UIEdgeInsets(top: textOffset, left: textOffset, bottom: textOffset, right: textOffset)
        textView.font = .pingFangRegular(ofSize: .titleMedium)
        textView.textColor = .textColorPrimary
        textView.isEditable = false
        textView.isScrollEnabled = false
        textView.delegate = self
        return textView
    }()
}

extension ProfileAboutDetailViewController: UITextViewDelegate {
    func textViewDidChangeSelection(_ textView: UITextView) {
        scrollView.transform = .identity.translatedBy(x: 0, y: 0)
    }
}

extension ProfileAboutDetailViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
    override var nx_shadowColor: UIColor? {
        return .bgColorSecondarycontainerActive
    }
}
