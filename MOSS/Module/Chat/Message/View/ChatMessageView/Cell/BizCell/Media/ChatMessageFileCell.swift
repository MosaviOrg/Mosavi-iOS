//
//  ChatMessageFileCell.swift
//  MOSS
//

import MossClientUI
import UIKit
import MossKit
import SnapKit
import Lottie

class ChatMessageFileCell: ChatMessageBaseCell, MessageFileModelDelegate {

    var fileModel: MessageFileModel? {
        return cellModel as? MessageFileModel
    }

//    override func prepareForReuse() {
//        super.prepareForReuse()
//        fileModel?.fileDelegate = nil
//    }

    override func updateUI() {
        super.updateUI()
        fileModel?.fileDelegate = self

        let ownerSelf = cellModel?.ownerType == .`self`
        fileNameLabel.text = fileModel?.fileName
        fileLogoView.fileName = fileModel?.fileName
        fileSizeLabel.text = FileManager.formatFileSize(fileModel?.fileSize ?? 0)

        if fileModel?.needDownload == true {
            // Not available locally; needs to be downloaded or is downloading.
            if fileModel?.isDownloading == true {
                fileLogoView.state = .downloading
            } else {
                fileLogoView.state = .initial
            }
        } else {
            // Available locally.
            fileLogoView.state = .downloaded
        }

        fileBackView.snp.remakeConstraints { make in
            make.top.bottom.equalToSuperview()
            if ownerSelf {
                make.left.equalToSuperview()
                make.right.equalToSuperview()
            } else {
                make.right.equalToSuperview()
                make.left.equalToSuperview()
            }
        }
    }

    // MARK: UI
    override func setupSubviews() {
        super.setupSubviews()
        containerView.addSubview(fileBackView)
        fileBackView.addSubview(fileNameLabel)
        fileBackView.addSubview(fileSizeLabel)
        fileBackView.addSubview(fileLogoView)
    }

    override func buildConstraints() {
        super.buildConstraints()
        fileNameLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(8)
            make.top.equalToSuperview().offset(6)
            make.right.equalTo(fileLogoView.snp.left).offset(-4)
        }
        fileLogoView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(6)
            make.right.equalToSuperview().inset(4)
            make.size.equalTo(FileLogoView.viewSize)
        }
        fileSizeLabel.snp.makeConstraints { make in
            make.leading.equalTo(fileNameLabel)
            make.trailing.equalTo(fileNameLabel)
            make.bottom.equalToSuperview().offset(-4)
        }
    }

    lazy var fileBackView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        view.layer.cornerRadius = 4.0
        return view
    }()

    lazy var fileNameLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangMedium(ofSize: .titleMedium)
        label.textColor = .textColorPrimary
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingMiddle
        return label
    }()

    lazy var fileSizeLabel: UILabel = {
        let label = UILabel()
        label.font = .pingFangLight(ofSize: .bodySmall)
        label.textColor = .textColorPlaceholder
        return label
    }()

    lazy var fileLogoView: FileLogoView = {
        let view = FileLogoView()
        return view
    }()

    // MARK: Delegate funtions

    func fileDownloadStart() {
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            fileLogoView.state = .downloading
        }
    }

    func fileDownloadStop(error: Error?) {
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            if error != nil {
                // Download failed.
                MSAlert.showToast(title: "file_preview_download_failed".localized)
                fileLogoView.state = .initial
            } else {
                // Download succeeded; refresh the BAR countdown.
                updateBARCountdown()
                fileLogoView.state = .downloaded
            }
        }
    }
}
