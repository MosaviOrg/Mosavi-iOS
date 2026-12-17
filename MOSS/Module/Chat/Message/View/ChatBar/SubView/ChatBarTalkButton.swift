//
//  ChatBarTalkButton.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit

class ChatBarTalkButton: BaseView {

    let normalTitle = "audio_message_hold_to_talk".localized
    let highlightTitle = "audio_message_panel_release_send".localized
    let cancelTitle = "audio_message_panel_release_cancel".localized

    var normalColor: UIColor { .bgColorEnterContainer }
    var highlightColor: UIColor { .bgColorEnterContainerActive }

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.masksToBounds = true
        layer.cornerRadius = 4.0
        backgroundColor = normalColor
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var touchBegin: (() -> Void)?
    var touchMove: ((Bool) -> Void)?
    var touchCancel: (() -> Void)?
    var touchEnd: (() -> Void)?

    private var isReset: Bool = true

    /// Reset button if beyond record time limit
    public func reset() {
        isReset = true
        backgroundColor = normalColor
        titleLabel.text = normalTitle
    }

    // MARK: Touch

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if ChatCallServiceInstance.checkInCalling() == true {
            return
        }
        isReset = false
        backgroundColor = highlightColor
        titleLabel.text = highlightTitle
        touchBegin?()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if isReset {
            return
        }
        let curPoint = touches.first!.location(in: self)
        let moveIn = curPoint.x >= 0 && curPoint.x <= self.bounds.width && curPoint.y >= 0 && curPoint.y <= self.bounds.height
        titleLabel.text = moveIn ? highlightTitle : self.cancelTitle
        touchMove?(!moveIn)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if isReset {
            return
        }
        backgroundColor = normalColor
        titleLabel.text = normalTitle
        let curPoint = touches.first!.location(in: self)
        let moveIn = curPoint.x >= 0 && curPoint.x <= self.bounds.width && curPoint.y >= 0 && curPoint.y <= self.bounds.height
        if moveIn {
            touchEnd?()
        } else {
            touchCancel?()
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        backgroundColor = normalColor
        titleLabel.text = normalTitle
        touchCancel?()
    }

    // MARK: UI

    override func setupSubviews() {
        addSubview(titleLabel)
    }

    override func buildConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.textColor = .textColorPrimary
        label.textAlignment = .center
        label.text = normalTitle
        return label
    }()
}
