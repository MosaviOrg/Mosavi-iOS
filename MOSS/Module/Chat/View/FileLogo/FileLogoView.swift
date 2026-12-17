//
//  FileLogoView.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import Lottie

class FileLogoView: BaseView {
    enum State {
        case initial        // Initial state (shows the download icon)
        case downloading    // Downloading
        case downloaded     // Downloaded (shows the file type icon)
    }

    static let viewSize: CGSize = CGSize(width: 38, height: 46)

    override init(frame: CGRect) {
        super.init(frame: .init(origin: .zero, size: Self.viewSize))
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// The file type is detected from the file name internally
    var fileName: String? {
        didSet {
            if let fileName {
                fileType = FileType(for: fileName)
            }
        }
    }

    private(set) var fileType: FileType = .universal {
        didSet {
            updateType()
        }
    }

    /// Defaults to the initial state
    var state: State = .initial {
        didSet {
            updateState()
        }
    }

    func updateType() {
        fileLogoBackView.image = fileType.backImage
        fileLogoView.image = fileType.image
    }

    func updateState() {
        switch state {
        case .initial:
            fileLogoBackView.isHidden = false
            fileLogoView.isHidden = true
            downloadIconView.isHidden = false
            downloadingView.stop()
            downloadingView.isHidden = true
        case .downloading:
            fileLogoBackView.isHidden = false
            fileLogoView.isHidden = true
            downloadIconView.isHidden = true
            downloadingView.play()
            downloadingView.isHidden = false
        case .downloaded:
            fileLogoBackView.isHidden = true
            fileLogoView.isHidden = false
            downloadIconView.isHidden = true
            downloadingView.stop()
            downloadingView.isHidden = true
        }
    }

    override func setupSubviews() {
        addSubview(fileLogoBackView)
        addSubview(fileLogoView)
        addSubview(downloadIconView)
        addSubview(downloadingView)
    }

    override func buildConstraints() {
        fileLogoBackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        fileLogoView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        downloadIconView.snp.makeConstraints { make in
            make.width.height.equalTo(16.0)
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(0.0)
        }
        downloadingView.snp.makeConstraints { make in
            make.width.height.equalTo(22.0)
            make.center.equalToSuperview()
        }
    }

    lazy var fileLogoView: UIImageView = {
        let view = UIImageView(image: .fileLogoUniversal)
        view.isHidden = true
        return view
    }()

    lazy var fileLogoBackView: UIImageView = {
        return UIImageView(image: .fileLogoBackGreen)
    }()

    lazy var downloadIconView: UIImageView = {
        let imageView = UIImageView(image: .iconDownload)
        imageView.isHidden = false
        return imageView
    }()

    lazy var downloadingView: LottieAnimationView = {
        let filePath: String! = Bundle.main.path(forResource: "file_downloading", ofType: "json")
        let view = LottieAnimationView(filePath: filePath)
        view.loopMode = .loop
        view.contentMode = .scaleAspectFit
        view.isHidden = true
        return view
    }()
}
