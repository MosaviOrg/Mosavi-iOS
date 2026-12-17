//
//  MomentsPostInputBar.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import UITextView_Placeholder

protocol MomentsPostInputBarDelegate: AnyObject {
    func inputBarWillShow(_ inputBar: MomentsPostInputBar)
    func inputBarWillDismiss(_ inputBar: MomentsPostInputBar)

    func inputBar(_ inputBar: MomentsPostInputBar, didChangeText text: String)
    func inputBar(_ inputBar: MomentsPostInputBar, didChangeHeight height: CGFloat)
    func inputBar(_ inputBar: MomentsPostInputBar, willSendText text: String) async -> Bool
    func inputBarDidSendTextSuccess(_ inputBar: MomentsPostInputBar)
}

extension MomentsPostInputBarDelegate {
    func inputBarWillShow(_ inputBar: MomentsPostInputBar) {}
    func inputBarWillDismiss(_ inputBar: MomentsPostInputBar) {}
    func inputBarDidSendTextSuccess(_ inputBar: MomentsPostInputBar) {}
}

class MomentsPostInputBar: BaseView {

    var keyboardHeight: CGFloat = 0
    /// Offset between the bar and the keyboard after the keyboard appears, set externally
    var keyboardOffset: CGFloat = 0 {
        didSet {
            onKeyboardShow()
        }
    }

    weak var delegate: MomentsPostInputBarDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .bgColorEnter
        addObservers()
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// Temporarily stores info of the post being commented on, designed for the Feed
    struct PostInfo {
        /// Relative coordinates of the replied post or comment in the list
        var replyFrame: CGRect?
        var postID: String?
        var replyModel: MomentsPostReplyModel?
    }

    var postInfo: PostInfo? {
        didSet {
            textView.placeholder = placeholderText
        }
    }

    func show(with postInfo: PostInfo? = nil) {
        self.postInfo = postInfo
        textView.becomeFirstResponder()
    }

    func dismiss() {
        textView.resignFirstResponder()
    }

    func viewDidAppear() {
        addObservers()
    }

    func viewWillDisappear() {
        textView.resignFirstResponder()
        removeObservers()
    }

    var placeholderText: String {
        if let replyUserName = postInfo?.replyModel?.userModel?.userName {
            return "\("moments_feed_post_comment_reply_verb".localized)\(replyUserName): "
        }
        return "\("moments_feed_post_main_comment_hint".localized): "
    }

    var isEmpty: Bool {
        return textView.text.isEmpty
    }

    /// Marks whether a comment is currently being sent, to prevent duplicate sends
    var isSending: Bool = false

    // MARK: - Subviews

    override func setupSubviews() {
        addSubview(textView)
        addSubview(separatorLine)
    }

    override func buildConstraints() {
        let inputLROffset = MomentsPostBaseUI.Input.inputPaddingLR
        let inputTBOffset = MomentsPostBaseUI.Input.inputPaddingTB
        textView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(inputTBOffset)
            make.bottom.equalToSuperview().offset(-inputTBOffset)
            make.left.equalToSuperview().offset(inputLROffset)
            make.right.equalToSuperview().offset(-inputLROffset)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var textView: UITextView = {
        let textView = UITextView()
        textView.textContainerInset = .init(top: 9, left: 4, bottom: 9, right: 4)
        textView.textColor = .textColorPrimary
        textView.backgroundColor = .bgColorEnterContainer
        textView.font = .pingFangRegular(ofSize: .bodyMedium)
        textView.returnKeyType = .send
        textView.layer.cornerRadius = 4.0
        textView.layer.masksToBounds = true
        textView.kbMoving.enable = false
        textView.scrollsToTop = false
        textView.delegate = self
        textView.enablesReturnKeyAutomatically = true
        textView.placeholder = "moments_feed_post_main_comment_hint".localized
        textView.placeholderColor = .textColorPlaceholder
        return textView
    }()

    lazy var separatorLine: UIView = {
        let line = UIView()
        line.backgroundColor = .componentStroke
        return line
    }()
}
