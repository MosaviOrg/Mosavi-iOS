//
//  ForwardSendFileCell.swift
//  MOSS
//

import MossClientUI
import SnapKit
import MossKit

class ForwardSendFileCell: BaseTableViewCell, ChatForwardSendCellProtocol {

    static let fileWidth: CGFloat = 234
    static let fileHeight: CGFloat = 76
    static let bottomPadding: CGFloat = 4
    static var cellHeight: CGFloat {
        return fileHeight + bottomPadding
    }

    func bind(sharedData: ForwardSharedData?) {
        guard case let .file(file) = sharedData?.firstItem else {
            return
        }
        switch file {
        case .local(let url, let name):
            update(localFile: url, name: name)
        case .remote(let url, let name, let size):
            update(remoteFile: url, name: name, size: size)
        case .encryptedRemote(let file):
            update(encryptedFile: file)
        }
    }

    func update(localFile url: URL, name: String) {
        fileNameLabel.text = name
        if let fileSize = FileManager.getFileSize(url) {
            fileSizeLabel.text = FileManager.formatFileSize(fileSize)
        }
        fileLogoView.fileName = name
    }

    func update(remoteFile url: URL, name: String, size: Int64) {
        fileNameLabel.text = name
        fileSizeLabel.text = FileManager.formatFileSize(size)
        fileLogoView.fileName = name
    }

    func update(encryptedFile file: ForwardSharedItem.EncryptedFile) {
        fileNameLabel.text = file.name
        fileSizeLabel.text = FileManager.formatFileSize(file.size)
        fileLogoView.fileName = file.name
    }

    // MARK: - UI

    override func setupSubviews() {
        contentView.addSubview(containerView)
        containerView.addSubview(fileLogoView)
        containerView.addSubview(fileNameLabel)
        containerView.addSubview(fileSizeLabel)
    }

    override func buildConstraints() {
        containerView.snp.makeConstraints { make in
            make.top.centerX.equalToSuperview()
            make.width.equalTo(Self.fileWidth)
            make.height.equalTo(Self.fileHeight)
        }
        fileNameLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(8)
            make.top.equalTo(fileLogoView)
            make.right.equalTo(fileLogoView.snp.left).inset(4)
        }
        fileLogoView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(6)
            make.right.equalToSuperview().inset(4)
        }
        fileSizeLabel.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-4)
            make.left.right.equalTo(fileNameLabel)
        }
    }

    lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        view.layer.cornerRadius = 4
        view.layer.masksToBounds = true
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
        view.state = .downloaded
        return view
    }()
}
