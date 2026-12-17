//
//  GroupCallingPopupView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

protocol GroupCallingPopupViewDelegate: AnyObject {
    @MainActor func groupCallingPopupViewDidTapped()
}

class GroupCallingPopupView: BaseView {

    static var callingPopupCenter: CGPoint?

    weak var delegate: GroupCallingPopupViewDelegate?

    init() {
        let size = CGSize(width: ChatCallBaseUI.Group.callingPopupWidth,
                          height: ChatCallBaseUI.Group.callingPopupHeight)
        super.init(frame: .init(origin: .zero, size: size))
        backgroundColor = .bgColorContainer
        layer.cornerRadius = 6.0
        layer.masksToBounds = true
        setupGesture()
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Update

    var callText: String? {
        didSet {
            callLabel.text = callText ?? "video_call_float_waiting".localized
        }
    }

    var enableVideo: Bool = false {
        didSet {
            videoIcon.image = enableVideo ? .callVideoGreen18 : .callVideoGray18
        }
    }

    var enableVoice: Bool = false {
        didSet {
            voiceIcon.image = enableVoice ? .callVoiceGreen18 : .callVoiceGray18
        }
    }

    var bottomSafePadding = SAFE_AREA_INSETS.bottom + 60.0
    public func updateKeyboardHeight(height: CGFloat) {
        if height == 0 {
            bottomSafePadding = 60.0 + SAFE_AREA_INSETS.bottom
        } else {
            bottomSafePadding = 60.0 + height
        }
        adjustPositionAfterPan()
    }

    // MARK: - Gesture

    private var initialCenter: CGPoint = .zero

    private func setupGesture() {
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            self?.delegate?.groupCallingPopupViewDidTapped()
        }
        addGestureRecognizer(tap)

        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        addGestureRecognizer(panGesture)
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let superview = self.superview else { return }

        let translation = gesture.translation(in: superview)

        switch gesture.state {
        case .began:
            initialCenter = self.center
        case .changed:
            self.center = CGPoint(x: initialCenter.x + translation.x, y: initialCenter.y + translation.y)
        case .ended, .cancelled:
            adjustPositionAfterPan()
        default:
            break
        }
    }

    private func adjustPositionAfterPan() {
        guard let superview = self.superview else { return }

        let targetX: CGFloat

        if self.center.x < superview.bounds.width / 2 {
            targetX = self.frame.width / 2 + 16
        } else {
            targetX = superview.bounds.width - self.frame.width / 2 - 16
        }

        let targetY: CGFloat
        let topSafePadding = SAFE_AREA_INSETS.top
        targetY = max(self.frame.height / 2 + topSafePadding, min(self.center.y, superview.bounds.height - self.frame.height / 2 - bottomSafePadding))

        UIView.animate(withDuration: 0.25) {
            self.center = CGPoint(x: targetX, y: targetY)
            Self.callingPopupCenter = self.center
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        addSubview(callIcon)
        addSubview(callLabel)
        addSubview(bottomView)
        bottomView.addSubview(videoIcon)
        bottomView.addSubview(voiceIcon)
    }

    override func buildConstraints() {
        callIcon.snp.makeConstraints { make in
            make.width.height.equalTo(24)
            make.top.equalToSuperview().offset(16)
            make.centerX.equalToSuperview()
        }
        callLabel.snp.makeConstraints { make in
            make.top.equalTo(callIcon.snp.bottom).offset(4)
            make.centerX.equalToSuperview()
        }
        bottomView.snp.makeConstraints { make in
            make.left.right.bottom.equalToSuperview()
            make.height.equalTo(22)
        }
        videoIcon.snp.makeConstraints { make in
            make.width.height.equalTo(18)
            make.centerY.equalToSuperview()
            make.right.equalTo(bottomView.snp.centerX).offset(-4)
        }
        voiceIcon.snp.makeConstraints { make in
            make.width.height.equalTo(18)
            make.centerY.equalToSuperview()
            make.left.equalTo(bottomView.snp.centerX).offset(4)
        }
    }

    lazy var callIcon: UIImageView = {
        return UIImageView(image: .callVoiceCell24)
    }()

    lazy var callLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .bodySmall)
        label.textColor = .brand7
        label.text = "video_call_float_waiting".localized
        return label
    }()

    lazy var bottomView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorBrandLight
        return view
    }()

    lazy var videoIcon: UIImageView = {
        return UIImageView(image: .callVideoGray18)
    }()

    lazy var voiceIcon: UIImageView = {
        return UIImageView(image: .callVoiceGray18)
    }()
}
