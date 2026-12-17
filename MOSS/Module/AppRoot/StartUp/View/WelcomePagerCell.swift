//
//  WelcomePagerCell.swift
//  MOSS
//

import UIKit
import FSPagerView
import Lottie
import SnapKit

struct WelcomeInfo: Decodable {
    let imageName: String
    let titleKey: String
    let descKey: String
    let lottieName: String

    enum CodingKeys: String, CodingKey {
        case imageName = "image_name"
        case titleKey = "title_key"
        case descKey = "desc_key"
        case lottieName = "lottie_name"
    }
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.imageName = try container.decode(String.self, forKey: .imageName)
        self.titleKey = try container.decode(String.self, forKey: .titleKey)
        self.descKey = try container.decode(String.self, forKey: .descKey)
        self.lottieName = try container.decode(String.self, forKey: .lottieName)
    }
}

class WelcomePagerCell: FSPagerViewCell {

    var cellInfo: WelcomeInfo?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSubview()
        buildConstaints()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func refreshInfo(info: WelcomeInfo?) {
        guard let cellInfo = info else {
            return
        }
//        if let image = UIImage(named: cellInfo.imageName) {
//            titleImageView.image = image
//        } else {
//            titleImageView.image = nil
//        }

//        refreshLottie(resource: cellInfo.lottieName)
        titleLabel.text = cellInfo.titleKey.localized
        titleLabel.sizeToFit()
        descLabel.text = cellInfo.descKey.localized
        descLabel.sizeToFit()
    }

//    var lottieView: LottieAnimationView?
//    func refreshLottie(resource: String? = nil) {
//        guard let resource else {
//            return
//        }
//        if let lottieView {
//            lottieView.removeFromSuperview()
//            self.lottieView = nil
//        }
//        let filePath: String! = Bundle.main.path(forResource: resource, ofType: "json")
//        let view = LottieAnimationView(filePath: filePath)
//        view.loopMode = .loop
//        view.contentMode = .scaleAspectFit
//        lottieView = view
//        lottieBackView.addSubview(lottieView!)
//        lottieView?.snp.makeConstraints { make in
//            make.edges.equalToSuperview()
//        }
//    }

    func didEndDisplaying() {
//        lottieView?.stop()
    }
    
    func willDisplay() {
//        lottieView?.play()
    }

    // MARK: UI
    private func setupSubview() {
//        addSubview(titleImageView)
//        addSubview(lottieBackView)
        addSubview(titleLabel)
        addSubview(descLabel)
    }

    private func buildConstaints() {
//        titleImageView.snp.makeConstraints { make in
//            make.top.equalToSuperview()
//            make.centerX.equalToSuperview()
//            make.width.equalToSuperview().offset(-88)
//            make.height.equalTo(titleImageView.snp.width)
//        }
//        lottieBackView.snp.makeConstraints { make in
//            make.width.equalToSuperview()
//            make.height.equalTo(lottieBackView.snp.width)
//            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top)
//            make.centerX.equalToSuperview()
//        }
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.centerX.equalToSuperview()
            make.width.equalToSuperview().offset(-80.0)
            make.height.equalTo(44.0)
        }
        descLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom)
            make.centerX.equalToSuperview()
            make.width.equalTo(titleLabel)
        }
    }
    
    // MARK: Subview
//    lazy var lottieBackView: UIView = {
//        let view = UIView()
//        view.isHidden = true
//        return view
//    }()

    private lazy var titleImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangMedium(ofSize: 32)
        label.textColor = .textColorPrimary
        label.adjustsFontSizeToFitWidth = true
        label.textAlignment = .center
        return label
    }()
    
    private lazy var descLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangMedium(ofSize: .bodyMedium)
        label.textColor = .textColorPrimary
        label.numberOfLines = 0
        label.adjustsFontSizeToFitWidth = true
        return label
    }()
}
