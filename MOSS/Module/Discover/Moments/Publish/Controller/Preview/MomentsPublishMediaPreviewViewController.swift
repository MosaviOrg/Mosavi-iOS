//
//  MomentsPublishMediaPreviewViewController.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import JXPhotoBrowser
import SDWebImage

class MomentsPublishMediaPreviewViewController: MSPhotoBrowser {

    var deleteBlock: ((Int) -> Void)?

    var mediaData: [MomentsPublishViewModel.Media] = []
    let initIndex: Int
    init(initIndex: Int, mediaData: [MomentsPublishViewModel.Media]) {
        self.initIndex = initIndex
        self.mediaData = mediaData
        super.init()
        setupBrowser()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        // Image memory release
        SDImageCache.shared.clearMemory()
        MMILog("MomentsPublishMediaPreviewViewController deinit")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupSubviews()
        buildConstraints()
        playInitVideo()
    }

    var currentCell: JXPhotoBrowserCell?
    private func playInitVideo() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            guard let self else { return }
            if let videoCell = currentCell as? MomentsPublishVideoPreviewCell {
                videoCell.playOrPauseVideo(play: true)
            }
        }
    }

    // MARK: - UI

    private func setupSubviews() {
        view.addSubview(navigationBar)
        navigationBar.addSubview(titleLabel)
        navigationBar.addSubview(backButton)
        navigationBar.addSubview(deleteButton)
        titleLabel.text = "\(initIndex+1)/\(mediaData.count)"
    }

    private func buildConstraints() {
        navigationBar.snp.makeConstraints { make in
            make.left.right.top.equalToSuperview()
            make.height.equalTo(SAFE_AREA_INSETS.top + NAVI_BAR_HEIGHT)
        }
        backButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16.0)
            make.bottom.equalTo(navigationBar.snp.bottom).offset(-10.0)
            make.width.height.equalTo(24.0)
        }
        titleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalTo(backButton)
        }
        deleteButton.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-16.0)
            make.centerY.equalTo(backButton)
            make.width.height.equalTo(24.0)
        }
    }

    lazy var navigationBar: UIView = {
        let bar = UIView()
        bar.backgroundColor = .bgColorContainer
        return bar
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .textColorSecondary
        label.font = .pingFangSemibold(ofSize: .titleLarge)
        label.textAlignment = .center
        return label
    }()

    lazy var backButton: CustomButton = {
        let button = CustomButton()
        button.image = .backBlack24
        button.addTarget(self, action: #selector(backAction), for: .touchUpInside)
        return button
    }()

    lazy var deleteButton: CustomButton = {
        let button = CustomButton()
        button.image = .momentsPublishPreviewDelete
        button.addTarget(self, action: #selector(deleteAction), for: .touchUpInside)
        return button
    }()
}
