//
//  ChatBar.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MossKit
import YYText

struct ChatBarConfiguration {
    weak var delegate: ChatBarDelegate?
    var initDraftData: Data?
}

class ChatBar: BaseView {

    private var config: ChatBarConfiguration?
    init(configuration: ChatBarConfiguration) {
        super.init(frame: .zero)
        config = configuration
        backgroundColor = .bgColorEnter
        setupTalkButton()
        initCharBar()
    }

    private override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .bgColorEnter
        setupTalkButton()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public

    weak var delegate: ChatBarDelegate? {
        return config?.delegate
    }
    var status: ChatBarStatus = .none
    var isAllMuted = false {
        didSet {
            guard oldValue != isAllMuted else { return }
            applyAllMutedStatus()
        }
    }

    var quoteMessageModel: MessageModel? {
        didSet {
            // Must change status if quoteModel exist
            if quoteMessageModel != nil, !isAllMuted {
                beginKeyboardInput()
            }
            reloadQuote()
        }
    }

    var showQuoteView: Bool {
        return quoteMessageModel != nil && status != .voice
    }

    override var isFirstResponder: Bool {
        switch status {
        case .emoji, .more, .keyboard:
            return true
        default:
            return false
        }
    }

    public func initCharBar() {
        if let initDraftData = config?.initDraftData,
           let attributedTextRepresentation = try? JSONDecoder().decode(DraftTextRepresentation.self, from: initDraftData) {
            let attrText = attributedTextRepresentation.toAttributedString()
            setTextViewAttributedText(
                attrText,
                selectedRange: NSRange(location: attrText.length, length: 0),
                notifyChange: false
            )
        }
    }

    func adjustChatBarHeight(textHeight: CGFloat) {
        var height = textHeight
        height += ChatMessageBaseUI.ChatBar.inputTBOffset * 2.0
        if showQuoteView {
            height += ChatMessageBaseUI.ChatBar.quoteHeight + ChatMessageBaseUI.ChatBar.inputTBOffset
        }
        self.height = height
    }

    func cancelFirstResponder() {
        textView.resignFirstResponder()
        delegate?.statusWillChanged(from: status, to: .none)
        status = .none
        updateButtonStatus()
        resignFirstResponder()
    }

    func updateButtonStatus() {
        switch status {
        case .none:
            // Dismiss the keyboard and panels without changing the display state of textView and talkButton.
            emojiButton.image = .chatBarEmoji30
        case .voice:
            talkButton.isHidden = false
            textView.isHidden = true
            voiceButton.image = .chatBarKeyboard30
            emojiButton.image = .chatBarEmoji30
        case .emoji:
            talkButton.isHidden = true
            textView.isHidden = false
            voiceButton.image = .chatBarVoice30
            emojiButton.image = .chatBarKeyboard30
        case .more:
            talkButton.isHidden = true
            textView.isHidden = false
            voiceButton.image = .chatBarVoice30
            emojiButton.image = .chatBarEmoji30
        case .keyboard:
            talkButton.isHidden = true
            textView.isHidden = false
            voiceButton.image = .chatBarVoice30
            emojiButton.image = .chatBarEmoji30
        }
    }

    // MARK: - UI

    internal var stagingAttributedText: NSAttributedString?

    override func setupSubviews() {
        addSubview(contentView)
        addSubview(allMutedHintView)
        addSubview(separatorLine)
        contentView.addSubview(voiceButton)
        contentView.addSubview(textView)
        contentView.addSubview(talkButton)
        contentView.addSubview(emojiButton)
        contentView.addSubview(moreButton)
        contentView.addSubview(quoteView)
    }

    override func buildConstraints() {
        let iconOffset = ChatMessageBaseUI.ChatBar.iconOffset
        let inputTBOffset = ChatMessageBaseUI.ChatBar.inputTBOffset
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        textView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(inputTBOffset)
            make.bottom.equalToSuperview().offset(-inputTBOffset)
            make.left.equalTo(voiceButton.snp.right).offset(iconOffset)
            make.right.equalTo(emojiButton.snp.left).offset(-iconOffset)
        }
        voiceButton.snp.makeConstraints { make in
            make.width.height.equalTo(ChatMessageBaseUI.ChatBar.iconWH)
            make.left.equalToSuperview().offset(iconOffset * 2.0)
            make.bottom.equalToSuperview().inset(iconOffset)
        }
        talkButton.snp.makeConstraints { make in
            make.center.equalTo(textView)
            make.size.equalTo(textView)
        }
        allMutedHintView.snp.makeConstraints { make in
            make.left.equalTo(voiceButton.snp.right).offset(iconOffset)
            make.right.equalTo(emojiButton.snp.left).offset(-iconOffset)
            make.height.equalTo(ChatMessageBaseUI.ChatBar.inputHeight)
            make.centerY.equalTo(textView)
        }
        emojiButton.snp.makeConstraints { make in
            make.width.height.equalTo(ChatMessageBaseUI.ChatBar.iconWH)
            make.right.equalTo(moreButton.snp.left).offset(-iconOffset)
            make.bottom.equalToSuperview().inset(iconOffset)
        }
        moreButton.snp.makeConstraints { make in
            make.width.height.equalTo(ChatMessageBaseUI.ChatBar.iconWH)
            make.right.equalToSuperview().inset(iconOffset * 2.0)
            make.bottom.equalToSuperview().inset(iconOffset)
        }
        quoteView.snp.makeConstraints { make in
            make.height.equalTo(ChatMessageBaseUI.ChatBar.quoteHeight)
            make.width.equalTo(textView)
            make.bottom.equalToSuperview().offset(-inputTBOffset)
            make.left.equalTo(textView)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
        }
    }

    lazy var contentView: UIView = {
        return UIView()
    }()

    lazy var voiceButton: CustomButton = {
        let button = CustomButton()
        button.image = .chatBarVoice30
        button.addTarget(self, action: #selector(voiceButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var talkButton: ChatBarTalkButton = {
        let button = ChatBarTalkButton()
        button.isHidden = true
        return button
    }()

    lazy var textView: ChatBarTextView = {
        let textView = ChatBarTextView()
        let tbInset = ChatMessageBaseUI.ChatBar.inputTBInset
        textView.textContainerInset = .init(top: tbInset, left: 4, bottom: tbInset, right: 4)
        textView.textColor = .textColorPrimary
        textView.backgroundColor = .bgColorEnterContainer
        textView.font = CHAT_TEXT_FONT
        textView.linePositionModifier = makeChatBarLinePositionModifier()
        textView.returnKeyType = .send
        textView.layer.cornerRadius = 4.0
        textView.layer.masksToBounds = true
        textView.kbMoving.enable = false
        textView.scrollsToTop = false
        textView.delegate = self
        textView.insertNewLineAction = { [weak self] in
            self?.insertNewLineAtCursor()
        }
        textView.enablesReturnKeyAutomatically = true
        return textView
    }()

    lazy var allMutedHintView: UILabel = {
        let label = UILabel()
        label.isHidden = true
        label.isUserInteractionEnabled = false
        label.backgroundColor = .bgColorEnterContainer
        label.layer.cornerRadius = 4.0
        label.layer.masksToBounds = true
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .textColorDisabled
        label.textAlignment = .center
        label.text = "channel_chat_mute_all_members_enabled_input_area_hint".localized
        return label
    }()

    lazy var emojiButton: CustomButton = {
        let button = CustomButton()
        button.image = .chatBarEmoji30
        button.addTarget(self, action: #selector(emojiButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var moreButton: CustomButton = {
        let button = CustomButton()
        button.image = .chatBarMore30
        button.addTarget(self, action: #selector(moreButtonAction), for: .touchUpInside)
        return button
    }()

    lazy var quoteView: ChatBarQuoteView = {
        let view = ChatBarQuoteView()
        view.backgroundColor = .componentStroke
        view.layer.cornerRadius = 4.0
        view.layer.masksToBounds = true
        view.isHidden = true
        view.closeButton.addTarget(self, action: #selector(quoteCloseButtonAction), for: .touchUpInside)
        return view
    }()

    lazy var separatorLine: UIView = {
        let line = UIView()
        line.backgroundColor = .componentStroke
        return line
    }()
}
