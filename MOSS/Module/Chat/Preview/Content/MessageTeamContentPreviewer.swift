//
//  MessageTeamContentPreviewer.swift
//  MOSS
//

import MossClientUI
import MossClientDB
import SnapKit
import MossKit

class MessageTeamContentPreviewer: BaseView {

    let entity: MessageEntity
    init(entity: MessageEntity) {
        self.entity = entity
        super.init(frame: .init(origin: .zero, size: SCREEN_SIZE))
        backgroundColor = .bgColorContainer
        buildContents(entity: entity)
        calculateLayout()
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public func showInView(view: UIView) {
        updateUI()
        self.alpha = 0.0
        view.addSubview(self)
        UIView.animate(withDuration: 0.25) {
            self.alpha = 1.0
        }
    }

    private func dismissPreview() {
        UIView.animate(withDuration: 0.25) {
            self.alpha = 0.0
        } completion: { _ in
            self.removeFromSuperview()
        }
    }

    let contentTBPadding: CGFloat = 16.0
    let contentLRPadding: CGFloat = 24.0
    var contentWidth: CGFloat { self.width - contentLRPadding * 2.0 }
    var contentHeight: CGFloat = 0.0

    var contents: [MessageTeamContentModel.Content] = []
    private func updateUI() {
        scrollView.removeAllSubviews()
        contents.forEach { content in
            switch content {
            case let text as MessageTeamContentModel.Text:
                let textView = buildTextView(text: text)
                scrollView.addSubview(textView)
            case let image as MessageTeamContentModel.Image:
                let imageView = buildImageView(image: image)
                scrollView.addSubview(imageView)
            default:
                break
            }
        }

        scrollView.width = self.width
        scrollView.height = self.height
        scrollView.contentInset = .init(
            top: contentTBPadding,
            left: contentLRPadding,
            bottom: contentTBPadding,
            right: contentLRPadding
        )
        scrollView.contentSize = .init(
            width: contentWidth,
            height: contentHeight
        )
    }

    @objc private func scrollViewDidTapped() {
        if TextViewMenuView.isShowing {
            TextViewMenuView.shared.dismiss()
            return
        }
        dismissPreview()
    }

    // MARK: - UI

    private func buildTextView(text: MessageTeamContentModel.Text) -> ChatMessageTextView {
        let textView = ChatMessageTextView()
        textView.frame = text.rect
        textView.attrText = text.attrText
        textView.updateText()
        textView.selectRangeBlock = { [weak self] range in
            guard let self else { return }
            if range.length > 0 {
                TextViewMenuView.shared.refresh(textSelectAll: false)
                TextViewMenuView.shared.show(in: self, textView: textView)
            } else {
                TextViewMenuView.shared.dismiss()
            }
        }
        textView.selectAllBlock = { [weak self] in
            guard let self else { return }
            let menuView = TextViewMenuView.shared
            menuView.refresh(textSelectAll: true)
            menuView.show(in: self, textView: textView)
        }
        return textView
    }

    private func buildImageView(image: MessageTeamContentModel.Image) -> LoadingImageView {
        let imageView = LoadingImageView(loadingAnimationFilePath: AppTool.resourceLoadingAnimationFilePath)
        imageView.frame = image.rect
        imageView.setImage(with: image.url)
        return imageView
    }

    override func setupSubviews() {
        addSubview(scrollView)
    }

    lazy var scrollView: UIScrollView = {
        let view = UIScrollView()
        view.backgroundColor = .bgColorContainer
        view.alwaysBounceVertical = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(scrollViewDidTapped))
        view.addGestureRecognizer(tap)
        return view
    }()
}
