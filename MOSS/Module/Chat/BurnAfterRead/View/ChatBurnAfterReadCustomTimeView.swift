//
//  ChatBurnAfterReadCustomTimeView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

protocol ChatBurnAfterReadCustomTimeViewDelegate: AnyObject {
    func didSave(_ ttl: Int)
}

class ChatBurnAfterReadCustomTimeView: BaseView {
    static let lrPadding: CGFloat = 16
    static let containerHeight: CGFloat = 300 + SAFE_AREA_INSETS.bottom

    weak var delegate: ChatBurnAfterReadCustomTimeViewDelegate?

    override init(frame: CGRect) {
        let size = SCREEN_SIZE
        super.init(frame: .init(origin: .zero, size: size))
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func show(in superView: UIView) {
        superView.addSubview(self)
        backgroundOverlay.alpha = 0.0
        containerView.transform = CGAffineTransform(translationX: 0, y: Self.containerHeight)
        UIView.animate(withDuration: 0.25) { [weak self] in
            guard let self else { return }
            backgroundOverlay.alpha = 1.0
            containerView.transform = .identity
        }
    }

    func hide() {
        UIView.animate(withDuration: 0.25) { [weak self] in
            guard let self else { return }
            backgroundOverlay.alpha = 0.0
            containerView.transform = CGAffineTransform(translationX: 0, y: Self.containerHeight)
        } completion: { [weak self] _ in
            guard let self else { return }
            self.removeFromSuperview()
        }
    }

    /// Save action
    @objc func saveButtonAction() {
        delegate?.didSave(pickerView.selectedTimeInSeconds)
        hide()
    }

    /// Cancel action
    @objc func cancelButtonAction() {
        hide()
    }

    // MARK: - layout
    override func setupSubviews() {
        super.setupSubviews()
        addSubview(backgroundOverlay)
        addSubview(containerView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(pickerView)
        containerView.addSubview(blankView)
        containerView.addSubview(saveButton)
        containerView.addSubview(cancelButton)
    }
    
    override func buildConstraints() {
        super.buildConstraints()
        backgroundOverlay.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        containerView.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
            make.height.equalTo(Self.containerHeight)
        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.left.equalToSuperview().offset(Self.lrPadding)
            make.height.equalTo(44)
        }
        pickerView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom)
            make.left.right.equalToSuperview()
        }
        blankView.snp.makeConstraints { make in
            make.top.equalTo(pickerView.snp.bottom)
            make.left.right.equalToSuperview()
            make.height.equalTo(8)  // adjust height as needed
        }
        saveButton.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(blankView.snp.bottom)
            make.height.equalTo(48)
        }
        cancelButton.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(saveButton.snp.bottom)
            make.height.equalTo(48)
            make.bottom.equalToSuperview().inset(SAFE_AREA_INSETS.bottom)
        }
    }

    lazy var backgroundOverlay: UIView = {
        let view = UIView()
        view.backgroundColor = .black40
        let tapGesture =
            UITapGestureRecognizer(target: self, action: #selector(cancelButtonAction))
        view.addGestureRecognizer(tapGesture)
        return view
    }()

    lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        view.layer.cornerRadius = 16
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]  // top-left and top-right corners rounded
        view.layer.masksToBounds = true  // ensure subviews do not exceed the rounded corner bounds
        return view
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.text = "chat_disappear_msg_custom_time_picker_title".localized
        label.font = .pingFangSemibold(ofSize: .titleMedium)
        label.textColor = .textColorSecondary
        return label
    }()

    lazy var pickerView: ChatBurnAfterReadCustomTimePickerView = {
        let view = ChatBurnAfterReadCustomTimePickerView()
        view.backgroundColor = .clear
        return view
    }()

    lazy var blankView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorSecondarycontainer
        return view
    }()

    lazy var saveButton: CustomButton = {
        let button = CustomButton()
        button.titleText = "universal_save_button".localized
        button.titleColor = .brand7
        button.titleFont = .pingFangSemibold(ofSize: .markLarge)
        button.addActionBlock { [weak self] _ in
            self?.saveButtonAction()
        }

        return button
    }()

    lazy var cancelButton: CustomButton = {
        let button = CustomButton()
        button.titleText = "universal_cancel_button".localized
        button.titleColor = .textColorPrimary
        button.titleFont = .pingFangSemibold(ofSize: .markLarge)
        button.addActionBlock { [weak self] _ in
            self?.cancelButtonAction()
        }

        return button
    }()
}
