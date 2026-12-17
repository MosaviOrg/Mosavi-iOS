//
//  MomentsPublishTrashView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsPublishTrashView: BaseView {

    enum State {
        case off
        case on

        var image: UIImage? {
            switch self {
            case .off:
                return .momentsPublishTrashOff
            case .on:
                return .momentsPublishTrashOn
            }
        }

        var text: String {
            switch self {
            case .off:
                return "universal_delete".localized
            case .on:
                return "universal_drag_here_to_delete_instruction".localized
            }
        }

        var backgroundColor: UIColor {
            switch self {
            case .off:
                return .error6
            case .on:
                return .error6.withAlphaComponent(0.8)
            }
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        updateUI()
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func show() {
        guard isHidden else { return }
        self.alpha = 0
        self.isHidden = false
        UIView.animate(withDuration: 0.25) {
            self.alpha = 1.0
        }
    }

    func hide() {
        guard !isHidden else { return }
        UIView.animate(withDuration: 0.25) {
            self.alpha = 0
        } completion: { _ in
            self.isHidden = true
        }
    }

    var state: State = .off {
        didSet {
            updateUI()
            if oldValue == .off && state == .on {
                triggerImpactFeedback()
            }
        }
    }

    func updateUI() {
        backgroundColor = state.backgroundColor
        trashImageView.image = state.image
        trashLabel.text = state.text
    }

    // MARK: - Subview

    override func setupSubviews() {
        addSubview(trashImageView)
        addSubview(trashLabel)
    }

    override func buildConstraints() {
        trashImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(8.0)
            make.size.equalTo(CGSize(width: 30.0, height: 30.0))
        }
        trashLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(trashImageView.snp.bottom).offset(4.0)
        }
    }

    lazy var trashImageView: UIImageView = {
        return UIImageView()
    }()

    lazy var trashLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodySmall)
        label.textColor = .white100
        return label
    }()
}
