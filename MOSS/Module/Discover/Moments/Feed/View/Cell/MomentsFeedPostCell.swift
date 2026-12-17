//
//  MomentsFeedPostCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsFeedPostCell: MomentsFeedBaseCell {
    private(set) var model: MomentsPostModel?

    deinit {
        removeDelegate()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        removeDelegate()
    }

    @MainActor func configure(with model: MomentsPostModel) {
        self.model = model
        addDelegate()
        updateUI()
    }

    func updateUI() {
        guard let model else { return }
        updateInfoView(with: model)
        cellContentView.updateUI(with: model)
        actionView.updateUI(with: model)
        updateLocalInfoView(with: model)
        updateLikesView()
        updateReplyView()
    }

    private func addDelegate() {
        model?.delegate = self
        model?.userModel?.addDelegate(self)
    }

    private func removeDelegate() {
        model?.delegate = nil
        model?.userModel?.removeDelegate(self)
    }

    private func updateInfoView(with model: MomentsPostModel) {
        contentInfoView.updateUI(with: model)
    }

    private func updateLocalInfoView(with model: MomentsPostModel) {
        if let localInfoModel = model.localInfoModel {
            localInfoView.updateUI(with: localInfoModel)
            localInfoView.isHidden = false
        } else {
            localInfoView.updateUI(with: nil)
            localInfoView.isHidden = true
        }
    }

    // MARK: - UI

    override func setupSubviews() {
        super.setupSubviews()
        contentView.addSubview(contentInfoView)
        contentView.addSubview(cellContentBackView)
        contentView.addSubview(cellContentView)
        contentView.addSubview(actionView)
        contentView.addSubview(localInfoView)
        contentView.addSubview(separatorLine)
    }

    override func buildConstraints() {
        super.buildConstraints()

        contentInfoView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(MomentsPostBaseUI.containerPaddingTB)
            make.left.right.equalToSuperview().inset(MomentsPostBaseUI.Feed.containerPaddingLR)
            make.height.equalTo(MomentsPostBaseUI.avatarSize)
        }
        cellContentBackView.snp.makeConstraints { make in
            make.top.equalTo(contentInfoView.snp.bottom).offset(MomentsPostBaseUI.commonPadding)
            make.left.right.equalToSuperview().inset(MomentsPostBaseUI.Feed.containerPaddingLR)
            make.bottom.equalToSuperview().inset(MomentsPostBaseUI.containerPaddingTB)
        }
        cellContentView.snp.makeConstraints { make in
            make.top.equalTo(contentInfoView.snp.bottom).offset(MomentsPostBaseUI.commonPadding)
            make.left.equalToSuperview().inset(MomentsPostBaseUI.Feed.contentPaddingL)
            make.right.equalToSuperview().inset(MomentsPostBaseUI.Feed.containerPaddingLR)
        }
        actionView.snp.makeConstraints { make in
            make.top.equalTo(cellContentView.snp.bottom).offset(MomentsPostBaseUI.commonPadding)
            make.left.equalToSuperview().inset(MomentsPostBaseUI.Feed.contentPaddingL)
            make.right.equalToSuperview().inset(MomentsPostBaseUI.Feed.containerPaddingLR)
            make.height.equalTo(MomentsPostBaseUI.Actions.contentHeight)
        }
        localInfoView.snp.makeConstraints { make in
            make.top.equalTo(actionView.snp.bottom).offset(MomentsPostBaseUI.commonPadding)
            make.left.equalToSuperview().inset(MomentsPostBaseUI.Feed.contentPaddingL)
            make.right.equalToSuperview().inset(MomentsPostBaseUI.Feed.containerPaddingLR)
            make.height.equalTo(MomentsPostBaseUI.LocalInfo.contentHeight)
        }
        separatorLine.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.height.equalTo(UIDevice.onePixel)
            make.bottom.equalToSuperview()
        }
    }

    lazy var contentInfoView: MomentsPostInfoView = {
        let view = MomentsPostInfoView()
        return view
    }()

    lazy var cellContentBackView: UIView = {
        let view = UIView()
        let tap = UITapGestureRecognizer.gestureRecognizer { [weak self] _ in
            guard let self else { return }
            delegate?.handleActions(.pushToPostDetail, from: self)
        }
        view.addGestureRecognizer(tap)
        return view
    }()

    lazy var cellContentView: MomentsPostContentView = {
        let view = MomentsPostContentView()
        view.delegate = self
        return view
    }()

    lazy var actionView: MomentsPostActionView = {
        let view = MomentsPostActionView()
        view.commentAction = { [weak self] in
            guard let self else { return }
            delegate?.handleActions(.comment, from: self)
        }
        view.likeAction = { [weak self] in
            guard let self else { return }
            delegate?.handleActions(.like, from: self)
        }
        view.unlikeAction = { [weak self] in
            guard let self else { return }
            delegate?.handleActions(.unlike, from: self)
        }
        view.deleteAction = { [weak self] in
            guard let self else { return }
            delegate?.handleActions(.deletePost, from: self)
        }
        return view
    }()

    lazy var localInfoView: MomentsPostLocalInfoView = {
        let view = MomentsPostLocalInfoView()
        view.backViewTapAction = { [weak self] in
            guard let self else { return }
            delegate?.handleActions(.localPostRetry, from: self)
        }
        return view
    }()

    var likesView: MomentsFeedPostLikesView?

    var replyView: MomentsFeedReplyTableView?
}
