//
//  MomentsReplyTextPreviewViewController.swift
//  MOSS
//

import MossClientUI
import SnapKit
import MossKit

class MomentsReplyTextPreviewViewController: BaseViewController {

    let attrText: NSAttributedString
    init(attrText: NSAttributedString) {
        self.attrText = attrText
        super.init(nibName: nil, bundle: nil)
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .bgColorContainer
        updateUI()
    }

    private func updateUI() {
        let mutableAttrText = NSMutableAttributedString(attributedString: attrText)
        let font = UIFont.pingFangRegular(ofSize: .bodyLarge)
        let fullRange = NSRange(location: 0, length: mutableAttrText.length)

        mutableAttrText.addAttributes([
            .font: font,
            .foregroundColor: UIColor.textColorPrimary
        ], range: fullRange)

        mutableAttrText.enumerateAttribute(.link, in: fullRange, options: []) { value, range, _ in
            if value is URL {
                mutableAttrText.removeAttribute(.foregroundColor, range: range)
            }
        }

        textView.attributedText = mutableAttrText

        let top = nx_navigationBar?.height ?? 0
        let bottom = SAFE_AREA_INSETS.bottom
        scrollView.width = view.width
        scrollView.height = view.height - top - bottom
        scrollView.top = top

        let size = CGSize(width: view.width,
                          height: CGFloat.greatestFiniteMagnitude)
        let newSize = textView.sizeThatFits(size)
        scrollView.contentSize = CGSize(width: view.width, height: newSize.height)

        textView.size = CGSize(width: scrollView.width, height: scrollView.height)
    }

    override func setupSubviews() {
        view.addSubview(scrollView)
        scrollView.addSubview(textView)
    }

    lazy var scrollView: UIScrollView = {
        let view = UIScrollView()
        view.backgroundColor = .bgColorContainer
        view.alwaysBounceVertical = true
        view.contentInsetAdjustmentBehavior = .never
        return view
    }()

    lazy var textView: UITextView = {
        let textView = UITextView()
        textView.textContainerInset = UIEdgeInsets(top: 16, left: 16, bottom: 0, right: 16)
        textView.backgroundColor = .bgColorContainer
        textView.font = .pingFangRegular(ofSize: .bodyLarge)
        textView.textColor = .textColorPrimary
        textView.textAlignment = .left
        textView.isEditable = false
        textView.kbMoving.enable = false
        textView.tintColor = .friend3
        return textView
    }()
}

extension MomentsReplyTextPreviewViewController {
    override var nx_navigationBarBackgroundColor: UIColor? {
        return .bgColorPage
    }
}
