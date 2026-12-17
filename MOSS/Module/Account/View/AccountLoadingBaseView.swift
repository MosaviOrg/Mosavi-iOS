//
//  AccountLoadingBaseView.swift
//  MOSS
//

import MossClientUI
import Foundation
import Lottie
import SnapKit
import MossKit

class AccountLoadingBaseView: BaseView {
    weak var nav: UINavigationController?

    override init(frame: CGRect) {
        super.init(frame: .init(origin: .zero, size: SCREEN_SIZE))
        backgroundColor = .black70
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        nav?.view.isUserInteractionEnabled = true
    }

    public func showInView(view: UIView) {
        self.alpha = 0.0
        loadingView.play()
        updateUI()
        view.addSubview(self)
        // Responder.topNavigationController is nil while in the background
        // If this component is dismissed or destroyed in the background, Responder.topNavigationController is nil, so user interaction cannot be restored
        // So Responder.topNavigationController is saved into nav on show
        nav = Responder.topNavigationController
        nav?.view.isUserInteractionEnabled = false
        UIView.animate(withDuration: 0.25) {
            self.alpha = 1.0
        }
    }

    public func dismiss() {
        nav?.view.isUserInteractionEnabled = true
        UIView.animate(withDuration: 0.25) {
            self.alpha = 0.0
        } completion: { _ in
            self.loadingView.stop()
            self.removeFromSuperview()
        }
    }

    public func updateUI() {}

    // MARK: UI
    override func setupSubviews() {
        addSubview(loadingView)
        addSubview(textLabel)
    }

    override func buildConstraints() {
        loadingView.snp.makeConstraints { make in
            make.width.height.equalTo(80.0)
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(-80.0)
        }
        textLabel.snp.makeConstraints { make in
            make.top.equalTo(loadingView.snp.bottom).offset(16.0)
            make.centerX.equalToSuperview()
        }
    }

    lazy var loadingView: LottieAnimationView = {
        let filePath: String! = Bundle.main.path(forResource: "resource_loading", ofType: "json")
        let view = LottieAnimationView(filePath: filePath)
        view.loopMode = .loop
        view.contentMode = .scaleAspectFit
        return view
    }()

    lazy var textLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangRegular(ofSize: .bodyMedium)
        label.textColor = .white100
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()
}
