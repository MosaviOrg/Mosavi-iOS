//
//  ChatDetailClearGroupHistoryView.swift
//  MOSS
//

import MossClientUI
import SnapKit

class ChatDetailClearGroupHistoryView: BaseView {
    enum Scene {
        case group
        case channel
    }

    var scene: Scene = .group {
        didSet {
            updateLabelText()
        }
    }

    convenience init(scene: Scene) {
        self.init(frame: .zero)
        self.scene = scene
        updateLabelText()
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.bounds = .init(origin: .zero, size: .init(width: 0, height: 48.0))
        backgroundColor = .bgColorContainer
        setupGesture()
        updateLabelText()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var isSelected: Bool = false {
        didSet {
            imageView.image = isSelected ? .groupMemberSelect : .groupMemberUnselect
        }
    }
    private func setupGesture() {
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            guard let self else { return }
            self.isSelected = !self.isSelected
        }
        addGestureRecognizer(tap)
    }

    private func updateLabelText() {
        switch scene {
        case .group:
            label.text = "group_detail_clear_chat_history".localized
        case .channel:
            label.text = "group_detail_clear_chat_history".localized
        }
    }

    // MARK: UI

    override func setupSubviews() {
        addSubview(contentView)
        contentView.addSubview(imageView)
        contentView.addSubview(label)
    }

    override func buildConstraints() {
        contentView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.height.equalToSuperview()
            make.left.equalTo(imageView.snp.left)
            make.right.equalTo(label.snp.right)
        }
        imageView.snp.makeConstraints { make in
            make.width.height.equalTo(24.0)
            make.centerY.equalToSuperview()
            make.right.equalTo(label.snp.left).offset(-4)
        }
        label.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.left.equalTo(imageView.snp.right).offset(4)
        }
    }

    lazy var contentView: UIView = {
        return UIView()
    }()

    lazy var imageView: UIImageView = {
        return UIImageView(image: .groupMemberUnselect)
    }()

    lazy var label: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.text = nil
        return label
    }()
}
