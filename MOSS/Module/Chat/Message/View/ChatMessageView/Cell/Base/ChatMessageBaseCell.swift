//
//  ChatMessageBaseCell.swift
//  MOSS
//

import MossClientUI
import Lottie
import MossKit
import SnapKit
import UIKit

class ChatMessageBaseCell: BaseTableViewCell, ChatMessageCellProtocol {

    weak var delegate: ChatMessageCellDelegate?

    // MARK: Life cycle
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .none
        // The tableView transform is flipped horizontally, so contentView is flipped horizontally here as well.
        contentView.transform = CGAffineTransform(scaleX: 1, y: -1)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Update
    override func prepareForReuse() {
        super.prepareForReuse()
        loadingView.stop()
        countDownView.stop()
        quoteView.prepareForReuse()
        nameView.configure()
    }

    var cellModel: MessageModel? {
        didSet {
            cellModel?.delegate = self
            updateUI()
        }
    }

    // MARK: - Action

    @objc private func avatarAction() {
        delegate?.avatarButtonAction(model: cellModel)
    }

    @objc private func retryButtonAction() {
        delegate?.retryButtonAction(cell: self)
    }

    // MARK: - Subview

    override func setupSubviews() {
        contentView.addSubview(avatarView)
        contentView.addSubview(nameView)
        contentView.addSubview(containerView)
        contentView.addSubview(timeLabel)
        contentView.addSubview(loadingView)
        contentView.addSubview(retryButton)
        contentView.addSubview(quoteView)
        contentView.addSubview(countDownView)
    }

    override func buildConstraints() {
        avatarView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(MessageCellBaseUI.cellTBInset)
            make.right.equalToSuperview().inset(MessageCellBaseUI.cellLRInset)
            make.width.height.equalTo(MessageCellBaseUI.avatarWH)
        }
        containerView.snp.makeConstraints { make in
            make.top.equalTo(avatarView)
            // Before the model is assigned, only a default height is provided so subclass content can expand the container.
            make.bottom.equalTo(avatarView).priority(.low)
            make.width.equalTo(MessageCellBaseUI.containerDefaultWidth)
            make.right.equalTo(avatarView.snp.left).offset(-MessageCellBaseUI.avatarContainerOffset)
        }
        timeLabel.snp.makeConstraints { make in
            make.right.equalTo(containerView.snp.left).offset(-MessageCellBaseUI.timeOffset)
            make.bottom.equalTo(containerView)
        }
        retryButton.snp.makeConstraints { make in
            make.width.height.equalTo(MessageCellBaseUI.statusViewWH)
            make.bottom.equalTo(timeLabel.snp.top)
            make.right.equalTo(timeLabel)
        }
        loadingView.snp.makeConstraints { make in
            make.edges.equalTo(retryButton)
        }
        countDownView.snp.makeConstraints { make in
            make.edges.equalTo(retryButton)
        }
        quoteView.snp.makeConstraints { make in
            make.top.equalTo(containerView.snp.bottom).offset(MessageCellBaseUI.Quote.cellOffset)
            make.width.equalTo(MessageCellBaseUI.containerDefaultWidth)
            make.height.equalTo(MessageCellBaseUI.Quote.contentHeight)
            make.right.equalTo(containerView).inset(MessageCellBaseUI.Text.angleWidth)
        }
    }

    lazy var avatarView: AvatarView = {
        let avatarView = AvatarView()
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            guard let self else { return }
            delegate?.avatarButtonAction(model: cellModel)
        }
        avatarView.addGestureRecognizer(tap)
        let longPress = UILongPressGestureRecognizer.gestureRecognizer { [weak self] gesture in
            guard let self else { return }
            guard let long = gesture as? UILongPressGestureRecognizer else { return }
            if long.state == .began {
                delegate?.avatarButtonLongAction(model: cellModel)
            }
        }
        avatarView.addGestureRecognizer(longPress)
        return avatarView
    }()

    lazy var nameView: ChatMemberNameView = {
        let view = ChatMemberNameView()
        view.textColor = .textColorPlaceholder
        view.font = .pingFangRegular(ofSize: .bodySmall)
        view.isHidden = true
        return view
    }()

    lazy var containerView: UIView = {
        let view = UIView()
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            guard let self else { return }
            if canHandleTap {
                handleTapAction()
                return
            }
            delegate?.messageCellDidTapped(cell: self)
        }
        view.addGestureRecognizer(tap)
        if shouldAddDoubleTap {
            let doubleTap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
                guard let self else {
                    return
                }
                delegate?.messageCellDidDoubleTapped(cell: self)
            }
            doubleTap.numberOfTapsRequired = 2
            view.addGestureRecognizer(doubleTap)
        }
        let longPress = UILongPressGestureRecognizer.gestureRecognizer { [weak self] gesture in
            guard let self else {
                return
            }
            guard let long = gesture as? UILongPressGestureRecognizer else {
                return
            }
            if long.state == .began {
                delegate?.messageCellDidLongPressed(cell: self)
            }
        }
        view.addGestureRecognizer(longPress)
        return view
    }()

    lazy var quoteView: ChatMessageQuoteView = {
        let view = ChatMessageQuoteView()
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            guard let self else { return }
            delegate?.messageCellQuoteDidTapped(cell: self)
        }
        view.addGestureRecognizer(tap)
        view.isHidden = true
        return view
    }()

    lazy var timeLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorDisabled
        label.font = .pingFangRegular(ofSize: .bodyExtraSmall)
        return label
    }()

    lazy var retryButton: CustomButton = {
        let button = CustomButton()
        button.image = .messageRetry24
        button.imageView?.contentMode = .scaleAspectFit
        button.addTarget(self, action: #selector(retryButtonAction), for: .touchUpInside)
        button.isHidden = true
        return button
    }()

    lazy var loadingView: LottieAnimationView = {
        let filePath: String! = Bundle.main.path(forResource: "message_loading", ofType: "json")
        let view = LottieAnimationView(filePath: filePath)
        view.loopMode = .loop
        view.contentMode = .scaleAspectFit
        view.isHidden = true
        return view
    }()

    lazy var countDownView: LottieAnimationView = {
        let filePath: String! = Bundle.main.path(forResource: "message_countdown", ofType: "json")
        let view = LottieAnimationView(filePath: filePath)
        view.loopMode = .loop
        view.contentMode = .scaleAspectFit
        view.isHidden = true
        return view
    }()
}
