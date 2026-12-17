//
//  MessageModel.swift
//  MOSS
//

import MossClientDB
import MossClientRelay
import MossKit

extension MessageEntity {
    func transformModel(chatId: String, chatType: ChatType) -> MessageModel {
        let modelClass = modelType.modelClass
        let model = modelClass.init(entity: self)
        model.chatType = chatType
        model.chatID = chatId
        model.updateWithEntity(entity: self)
        model.calculateLayout()
        return model
    }
}

class MessageModel {
    weak var delegate: MessageModelDelegate?

    let messageID: String
    var userID: String
    var chatType: ChatType = .dm
    var chatID: String = ""
    var date: Date
    /// If message is deleted, this value will be greater than 0
    var deletedAt: Int64 = 0

    var messageType: MessageModelType = .text

    /// message send status from self
    var sendStatus: MessageSendStatus = .success

    var layoutModel = MessageLayoutModel()
    var userModel: MessageUserModel

    /// quote message model
    var quoteModel: MessageModel?
    /// Mark current model is quoted model
    var isQuote: Bool = false

    // MARK: Override property

    /// message owner type(self other system)
    /// Sub class cound override this property
    var ownerType: MessageOwnerType {
        return userID == AccountServiceInstance()?.loginPubkey ? .`self` : .other
    }

    /// Quote message abbreviation, subclass could override
    var quoteText: String {
        return userModel.userName + ": "
    }

    /// Quote message simple text in MessageCell Quote view, subclass could override
    var cellQuoteText: String {
        return userModel.userName + ": "
    }

    /// Allow recall, sub class could override this property
    var allowRecall: Bool {
        // Self message, allow recall within 2min
        if ownerType == .`self` {
            return date.isWithinXXMinutes(xx: 2)
        }
        return false
    }

    /// When the message model's content depends on another user, override this to return the embedded pubkey (e.g. a contact card message depends on the card user's pubkey), and override updateInnerUser to receive updates
    var innerPubkey: String? {
        return nil
    }

    // MARK: Init
    required init(entity: MessageEntity) {
        let date = Date(timeIntervalSince1970: TimeInterval(entity.createdAt))
        self.messageID = entity.id
        self.userID = entity.pubkey
        self.date = date
        self.deletedAt = entity.deletedAt
        self.messageType = entity.modelType
        self.sendStatus = entity.state.sendStatus
        self.userModel = MessageUserModel(pubkey: userID)
        updateUserModel()
    }

    init(messageID: String,
         userID: String,
         chatType: ChatType,
         chatID: String,
         date: Date,
         messageType: MessageModelType,
         sendStatus: MessageSendStatus) {
        self.messageID = messageID
        self.userID = userID
        self.chatType = chatType
        self.chatID = chatID
        self.date = date
        self.messageType = messageType
        self.sendStatus = sendStatus
        self.userModel = MessageUserModel(pubkey: userID)
        updateUserModel()
    }

    class func onInitialize() {}

    // MARK: Update
    public func updateUserModel() {
        let userEntity = UserMetadataOpr.shared.find(pubkey: userID)
        userModel.name = userEntity?.userName
        userModel.userAlias = userEntity?.userAlias
        userModel.avatarURL = userEntity?.pictureURL
        metadataFetchQueue.add(pubkey: userID, lastFetchAt: userEntity?.lastFetchAt)
    }

    /// Called when innerPubkey is updated; subclasses may override it to update the embedded user info
    public func updateInnerUser() {}

    public func updateWithEntity(entity: MessageEntity) {
        let date = Date(timeIntervalSince1970: TimeInterval(entity.createdAt))
        self.date = date
        self.deletedAt = entity.deletedAt
        self.messageType = entity.modelType
        self.sendStatus = entity.state.sendStatus
        self.userModel.updateModel(chatID: chatID, chatType: chatType)
        updateDisplayLayout()
        // update bar properties
        updateBARInfo(entity: entity)
        // Current model is not quote model
        guard isQuote != true else {
            return
        }
        // Current is not system cell
        guard ownerType != .system else {
            return
        }
        updateQuoteModel(quoteId: entity.parentId)
    }

    public func updateQuoteModel(quoteEntity: MessageEntity) {
        let modelType = quoteEntity.modelType
        let modelClass = modelType.modelClass
        let quoteModel = modelClass.init(entity: quoteEntity)
        quoteModel.chatType = chatType
        quoteModel.chatID = chatID
        quoteModel.isQuote = true
        quoteModel.updateWithEntity(entity: quoteEntity)
        self.quoteModel = quoteModel
        calculateQuoteLayout()
    }

    private func updateQuoteModel(quoteId: String?) {
        guard let quoteId else {
            return
        }
        guard let quoteEntity = MessageOpr.shared.find(id: quoteId) else {
            return
        }
        updateQuoteModel(quoteEntity: quoteEntity)
    }

    internal func calculateLayout() {}

    internal func calculateQuoteLayout() {}

    // MARK: Notify

    func notifyModelSent() {
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            delegate?.modelDidSend(model: self)
        }
    }

    func notifyModelUpdated() {
        DispatchQueue.asyncMain { [weak self] in
            guard let self else { return }
            delegate?.modelDidUpdated(model: self)
        }
    }
}

extension MessageModel: Hashable {
    static func == (lhs: MessageModel, rhs: MessageModel) -> Bool {
        return lhs.messageID == rhs.messageID
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(messageID)
    }
}

extension MessageModel: CustomDebugStringConvertible {
    @objc var debugDescription: String {
        var result = ""
        result += "- messageID: \(messageID)\n"
        result += "- userID: \(userID)\n"
        result += "- chatType: \(chatType)\n"
        result += "- chatID: \(chatID)\n"
        result += "- date: \(date)\n"
        result += "- messageType: \(messageType)\n"
        result += "- sendStatus: \(sendStatus)\n"
        result += "- ownerType: \(ownerType)\n"
        result += "- userModel: \(userModel.debugDescription)\n"
        if let quoteModel {
            result += "- quoteModel: \(quoteModel.debugDescription)\n"
        } else {
            result += "- quoteModel: nil\n"
        }

        return result
    }
}
