//
//  MomentsPostContentView.swift
//  MOSS
//

import MossClientUI
import SnapKit

protocol MomentsPostContentViewDelegate: AnyObject {
    func contentViewOverflowAction(_ contentView: MomentsPostContentView)
    func contentViewTapAction(_ contentView: MomentsPostContentView)
}

protocol MomentsPostContentViewProtocol: BaseView {
    func updateUI(with postModel: MomentsPostModel)
}

class MomentsPostContentView: BaseView {

    weak var delegate: MomentsPostContentViewDelegate?

    private var postID: String?
    private var model: MomentsPostContentModel?

    private var subViews: [MomentsPostContentViewProtocol] = []

    func updateUI(with postModel: MomentsPostModel) {
        self.model = postModel.contentModel

        // If the current view's postID differs from the new model's postID, clear existing views and re-render
        // Avoids re-rendering the content view of the same post
        if self.postID != postModel.postID {
            clearViews()
            renderView()
        }

        updateConstraints()
        subViews.forEach {
            $0.updateUI(with: postModel)
        }

        self.postID = postModel.postID
    }

    private func clearViews() {
        subViews.forEach { $0.removeFromSuperview() }
        subViews.removeAll()
    }

    private func createViews() -> [MomentsPostContentViewProtocol] {
        guard let model else { return [] }
        var views: [MomentsPostContentViewProtocol] = []
        // Add the text view
        if !model.content.isEmpty {
            views.append(contentTextView())
        }
        // Media
        if let firstMedia = model.mediaList.first {
            switch firstMedia {
            case .image:
                // Add the image view
                views.append(contentImageView())
            case .video:
                // Add the video view
                views.append(contentVideoView())
            case .unknown:
                break
            }
        }
        return views
    }

    /// Renders the corresponding views
    private func renderView() {
        let views = createViews()

        for (i, view) in views.enumerated() {
            addSubview(view)

            let lastView = subViews.last

            view.snp.makeConstraints { make in
                make.left.right.equalToSuperview()
                make.height.equalTo(0)  // Initial height, will be updated after model is set

                if let lastView = lastView {
                    // If there is a previous view, set the current view's top spacing
                    make.top.equalTo(lastView.snp.bottom).offset(MomentsPostBaseUI.commonPadding)
                } else {
                    // The first view starts from the top
                    make.top.equalToSuperview()
                }

                if i == views.count - 1 {
                    // The last view is pinned to the bottom
                    make.bottom.equalToSuperview()
                }
            }
            subViews.append(view)
        }
    }

    override func updateConstraints() {
        super.updateConstraints()
        guard let model else { return }
        // Update the height constraints of all subviews
        subViews.forEach {
            if let textView = $0 as? MomentsContentTextView {
                textView.snp.updateConstraints { make in
                    make.height.equalTo(model.layout.textLayout.height)
                }
            } else if let imageView = $0 as? MomentsContentImageView {
                imageView.snp.updateConstraints { make in
                    make.height.equalTo(model.layout.imageLayout.height)
                }
            } else if let videoView = $0 as? MomentsContentVideoView {
                videoView.snp.updateConstraints { make in
                    make.height.equalTo(model.layout.videoLayout.videoHeight)
                }
            }
        }
    }

    // MARK: - Subviews

    private func contentTextView() -> MomentsContentTextView {
        let textView = MomentsContentTextView()
        textView.textTapAction = { [weak self] in
            guard let self else { return }
            delegate?.contentViewTapAction(self)
        }
        textView.overflowAction = { [weak self] in
            guard let self else { return }
            delegate?.contentViewOverflowAction(self)
        }
        return textView
    }

    private func contentImageView() -> MomentsContentImageView {
        let imageView = MomentsContentImageView()
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            guard let self else { return }
            delegate?.contentViewTapAction(self)
        }
        imageView.addGestureRecognizer(tap)
        return imageView
    }

    private func contentVideoView() -> MomentsContentVideoView {
        let videoView = MomentsContentVideoView()
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            guard let self else { return }
            delegate?.contentViewTapAction(self)
        }
        videoView.addGestureRecognizer(tap)
        return videoView
    }
}
