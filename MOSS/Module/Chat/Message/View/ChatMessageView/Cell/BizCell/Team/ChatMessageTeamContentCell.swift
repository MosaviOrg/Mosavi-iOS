//
//  ChatMessageTeamContentCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit
import SDWebImage
import JXPhotoBrowser

class ChatMessageTeamContentCell: ChatMessageBaseCell {

    var contentModel: MessageTeamContentModel? {
        return cellModel as? MessageTeamContentModel
    }

    var imageViews: [LoadingImageView] = []
    override func updateUI() {
        super.updateUI()
        contentBackView.removeAllSubviews()
        imageViews.removeAll()
        guard let contentModel else { return }
        contentModel.contents.forEach { content in
            switch content {
            case let text as MessageTeamContentModel.Text:
                let textView = buildTextView(text: text)
                contentBackView.addSubview(textView)
            case let image as MessageTeamContentModel.Image:
                let imageView = buildImageView(image: image)
                imageViews.append(imageView)
                contentBackView.addSubview(imageView)
            default:
                break
            }
        }
    }

    override var canHandleTap: Bool {
        return true
    }

    override var shouldAddDoubleTap: Bool {
        return true
    }

    private func buildTextView(text: MessageTeamContentModel.Text) -> ChatMessageTextView {
        let textView = ChatMessageTextView()
        textView.frame = text.rect
        textView.attrText = text.attrText
        textView.updateText()
        textView.selectRangeBlock = { [weak self] range in
            guard let self else { return }
            guard let view = delegate?.messageView else { return }
            if range.length > 0 {
                if TextViewMenuView.shared.textView != textView {
                    TextViewMenuView.shared.textView?.textViewUnselectAll()
                }
                TextViewMenuView.shared.refresh(textSelectAll: false)
                TextViewMenuView.shared.show(in: view, textView: textView)
            } else {
                TextViewMenuView.shared.dismiss()
            }
        }
        textView.selectAllBlock = { [weak self] in
            guard let self else { return }
            guard let view = delegate?.messageView else { return }
            if TextViewMenuView.shared.textView != textView {
                TextViewMenuView.shared.textView?.textViewUnselectAll()
            }
            TextViewMenuView.shared.refresh(textSelectAll: true)
            TextViewMenuView.shared.show(in: view, textView: textView)
        }
        textView.doubleTapAction = { [weak self] in
            guard let self else { return }
            delegate?.messageCellDidDoubleTapped(cell: self)
        }
        textView.tapAction = { [weak self] _ in
            guard let self else { return }
            delegate?.messageCellDidTapped(cell: self)
        }
        return textView
    }

    private func buildImageView(image: MessageTeamContentModel.Image) -> LoadingImageView {
        let imageView = LoadingImageView(loadingAnimationFilePath: AppTool.resourceLoadingAnimationFilePath)
        imageView.frame = image.rect
        imageView.setImage(with: image.url)
        let tapGesture = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            guard let self else { return }
            imageViewDidTapped(imageView, image: image)
        }
        imageView.addGestureRecognizer(tapGesture)
        return imageView
    }

    private func imageViewDidTapped(_ imageView: LoadingImageView, image: MessageTeamContentModel.Image) {
        switch imageView.status {
        case .loading:
            break
        case .failed:
            imageView.setImage(with: image.url)
        case .success:
            let mediaData: [ImagePreviewItem] = contentModel?.contents.compactMap { content in
                if let _image = content as? MessageTeamContentModel.Image,
                   let item = content as? ImagePreviewItem {
                    if _image.thumbCacheExists || _image.imageCacheExists {
                        return item
                    }
                }
                return nil
            } ?? []
            let initIndex = mediaData.firstIndex { item in
                if let _image = item as? MessageTeamContentModel.Image {
                    return _image.contentID == image.contentID
                }
                return false
            } ?? 0
            let browser = ImagePreviewViewController(initIndex: initIndex, mediaData: mediaData)
            browser.setupDefaultPreviewMenu(handleQRCodeContent: { content in
                QRCodeServiceInstance()?.handleQRCodeContent(content: content)
            })
            browser.pageIndex = Int(initIndex)
            browser.show(method: .push(inNC: navigationController()))
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        super.setupSubviews()
        containerView.addSubview(contentBackView)
        containerView.addSubview(angleView)
    }

    override func buildConstraints() {
        super.buildConstraints()
        contentBackView.snp.makeConstraints { make in
            make.top.bottom.right.equalToSuperview()
            make.left.equalToSuperview().offset(MessageCellBaseUI.Text.angleWidth)
        }
        angleView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(MessageCellBaseUI.Text.angleMaxTopOffset)
            make.width.equalTo(MessageCellBaseUI.Text.angleWidth)
            make.right.equalTo(contentBackView.snp.left)
        }
    }

    lazy var contentBackView: UIView = {
        let view = UIView()
        view.backgroundColor = .bgColorContainer
        view.layer.cornerRadius = 4.0
        view.layer.masksToBounds = true
        return view
    }()

    lazy var angleView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .center
        imageView.image = .messageAngleOther
        return imageView
    }()
}
