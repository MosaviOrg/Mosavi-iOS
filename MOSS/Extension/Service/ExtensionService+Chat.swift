//
//  ExtensionService+Chat.swift
//  MOSS
//

import Foundation

typealias ChatDataKey = String
extension ChatDataKey {
    static let name = "name"
    static let alias = "alias"
    static let isMute = "is_mute"
    static let notificationActive = "notification_active"
    static let notificationUnreadCount = "notification_unread_count"
}
typealias ChatDataStruct = [ChatDataKey: Any]

extension ExtensionService {

    /// Key is chat id or user pubkey.
    /// Value is lightweight chat info used by app extensions.
    typealias ChatData = [String: ChatDataStruct]

    /// Clear extension share data when user logout
    public func clearExtensionChatData() {
        setExtensionChatData(chatData: nil)
    }

    public func setupExtensionChatData(chatData: ChatData) {
        setExtensionChatData(chatData: chatData)
    }

    /// Get username by pubkey, used in Extension app
    /// - Parameter key: User pubkey hex string
    /// - Returns: user display name, may be nil
    public func getExtensionChatName(key: String) -> String? {
        guard let chatStruct = getChatStruct(key: key) else {
            return nil
        }
        if let alias = chatStruct[.alias] as? String, alias.count > 0 {
            return alias
        }
        let name = chatStruct[.name] as? String
        return name
    }

    /// Get user isMute status, used in Extension app
    /// - Parameter key: User pubkey hex string
    public func getExtensionChatIsMute(key: String) -> Bool {
        guard let chatStruct = getChatStruct(key: key) else {
            return false
        }
        return chatStruct[.isMute] as? Bool ?? false
    }

    /// Updates the extension chat cache; an empty `alias` string removes the alias, `nil` keeps the existing value.
    public func updateExtensionChat(
        key: String,
        name: String? = nil,
        alias: String? = nil,
        isMute: Bool? = nil
    ) {
        var chatStruct = getChatStruct(key: key) ?? ChatDataStruct()

        if let name, name.count > 0 {
            chatStruct[.name] = name
        }
        if let alias {
            if alias.isEmpty {
                chatStruct.removeValue(forKey: .alias)
            } else {
                chatStruct[.alias] = alias
            }
        }
        if let isMute {
            chatStruct[.isMute] = isMute
        }
        setChatStruct(key: key, chatStruct: chatStruct)
    }

    func getChatStruct(key: String) -> ChatDataStruct? {
        guard let chatData = getExtensionChatData() else {
            return nil
        }
        guard let chatStruct: ChatDataStruct = chatData[key] else {
            return nil
        }
        return chatStruct
    }

    func setChatStruct(key: String, chatStruct: ChatDataStruct) {
        var chatData = getExtensionChatData() ?? ChatData()
        chatData[key] = chatStruct
        setExtensionChatData(chatData: chatData)
    }

    func removeExtensionChatValues(dataKeys: [ChatDataKey]) {
        guard var chatData = getExtensionChatData() else {
            return
        }
        for key in chatData.keys {
            var chatStruct = chatData[key] ?? ChatDataStruct()
            dataKeys.forEach { chatStruct.removeValue(forKey: $0) }
            chatData[key] = chatStruct
        }
        setExtensionChatData(chatData: chatData)
    }

    func updateExtensionChatData(_ update: (inout ChatData) -> Void) {
        var chatData = getExtensionChatData() ?? ChatData()
        update(&chatData)
        setExtensionChatData(chatData: chatData)
    }

    // MARK: - Private

    private func getExtensionChatData() -> ChatData? {
        let data: ChatData? = getExtensionData(key: .chatData)
        return data
    }

    private func setExtensionChatData(chatData: ChatData?) {
        setExtensionData(key: .chatData, value: chatData)
    }

}
