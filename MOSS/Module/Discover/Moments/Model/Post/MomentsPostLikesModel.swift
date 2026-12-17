//
//  MomentsPostLikesModel.swift
//  MOSS
//

import MossClientDB
import MossClientUI
import MossKit
import MossNostrKit
import YYText

class MomentsPostLikesModel: Copyable {
    private(set) var layout = MomentsPostLikesLayoutModel()

    private let lock = NSLock()
    private(set) var likesList: [PostLikesEntity] = []
    private(set) var likesCount: Int = 0

    /// For feed: rich text of liked user names
    private(set) var attributedText = NSAttributedString()

    /// For detail: list of liked user avatars; an empty string if there is no avatar
    var avatarList: [String] = []

    var userManager: MomentsUserManager? {
        return momentsService?.userManager
    }

    /// The current user's like data
    var selfLikesEntity: PostLikesEntity? {
        guard let loginPubkey = AccountServiceInstance()?.loginPubkey else {
            return nil
        }
        return likesList.first(where: { $0.authorPubkey == loginPubkey })
    }

    /// Whether the current user liked
    var isLiked: Bool {
        if likesList.isEmpty {
            return false
        }
        return selfLikesEntity != nil
    }

    var textAttributes: [NSAttributedString.Key: Any] {
        return [
            .foregroundColor: UIColor.textColorMoments.resolvedAppearanceColor,
            .font: UIFont.pingFangRegular(ofSize: .bodyMedium)
        ]
    }

    convenience init(with entity: PostEntity) {
        self.init()
        updateModel(with: entity)
    }

    // MARK: - Update

    func updateModel(with entity: PostEntity) {
        safeSetLikesList(entity.likesList, count: entity.likesCount)

        buildData()
        calculateLayout()
    }

    func buildData() {
        if isDetail {
            buildDetailAvatarList()
        } else {
            buildAttributedText()
        }
    }

    func calculateLayout() {
        if isDetail {
            layout.calculateLayoutForDetail(count: avatarList.count)
        } else {
            layout.calculateLayout(attributedString: attributedText)
        }
    }

    func safeSetLikesList(_ list: [PostLikesEntity], count: Int) {
        lock.lock()
        likesList = list
        likesCount = count
        lock.unlock()
    }

    func appendLikes(for entity: PostLikesEntity) {
        if safeAppendLikes(for: entity) {
            buildData()
            calculateLayout()
        }
    }

    func removeLikes(for likeID: String) {
        if safeRemoveLikes(for: likeID) {
            buildData()
            calculateLayout()
        }
    }

    private func safeAppendLikes(for entity: PostLikesEntity) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        // Do not add if it already exists
        if likesList.contains(where: { $0.authorPubkey == entity.authorPubkey }) {
            return false
        }
        likesList.append(entity)
        likesCount += 1
        return true
    }

    private func safeRemoveLikes(for likeID: String) -> Bool {
        lock.lock()
        defer { lock.unlock() }

        let index = likesList.firstIndex(where: { $0.likeId == likeID })
        guard let index else { return false }
        likesList.remove(at: index)
        likesCount -= 1
        return true
    }

    // MARK: - Feed

    func buildAttributedText() {
        if likesList.isEmpty {
            attributedText = NSAttributedString(string: "")
            return
        }

        // Take the maximum visible list of liked users
        let visibleLikesList = likesList.prefix(AppSettings.Moments.maxVisibleLikes)

        let mutableText = NSMutableAttributedString()

        for (index, entity) in visibleLikesList.enumerated() {
            // Get user info
            let userModel = userManager?.userModel(for: entity.authorPubkey)
            let userName = userModel?.shortenUserName ?? NostrUtils.shortenPubkey(entity.authorPubkey)

            // Add the user name to the rich text
            let nameRange = NSRange(location: mutableText.length, length: userName.count)
            mutableText.append(NSAttributedString(string: userName, attributes: textAttributes))

            // Create the highlight object
            let highlight = YYTextHighlight()

            // Add the tap action
            let pubkey = entity.authorPubkey
            highlight.tapAction = { [weak self] _, _, _, _ in
                guard self != nil else { return }
                // push to profile
                ContactServiceInstance()?.pushContactProfile(with: pubkey)
            }

            // Apply the highlight to the text
            mutableText.yy_setTextHighlight(highlight, range: nameRange)

            // If this is not the last user, add a separator
            if index < visibleLikesList.count - 1 {
                mutableText.append(NSAttributedString(string: "universal_list_separator".localized, attributes: textAttributes))
            }
        }
        // Add the overflow text
        appendOverFlowTextIfNeeded(to: mutableText)

        // Paragraph style: break lines by character
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineBreakMode = .byCharWrapping
        let lineHeight = ceil(UIFont.pingFangRegular(ofSize: .bodyMedium).lineHeight)
        paragraphStyle.minimumLineHeight = lineHeight
        paragraphStyle.maximumLineHeight = lineHeight
        mutableText.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: mutableText.length))

        attributedText = mutableText
    }

    /// When the count is exceeded, add the overflow text
    private func appendOverFlowTextIfNeeded(to mutableText: NSMutableAttributedString) {
        let overflowCount = likesList.count - AppSettings.Moments.maxVisibleLikes
        if overflowCount > 0 {
            let overflowText = " " + String(format: "moments_feed_post_and_more_likes_count".localized, String(likesList.count))
            let overflowAttributes = textAttributes
            mutableText.append(NSAttributedString(string: overflowText, attributes: overflowAttributes))
        }
    }
}
