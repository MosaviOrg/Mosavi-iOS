//
//  ChatMsgSendService+Task.swift
//  MOSS
//

extension ChatMsgSendService {

    struct SendTask {
        var chatId: String
        var eventId: String
        var task: Task<(), Never>
    }

    private static var lockKey: UInt8 = 0
    private var lock: NSLock {
        get {
            let value = objc_getAssociatedObject(self, &ChatMsgSendService.lockKey) as? NSLock
            return value ?? NSLock()
        }
        set {
            objc_setAssociatedObject(self, &ChatMsgSendService.lockKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    private static var sendTasksKey: UInt8 = 0
    /// Tasks currently sending
    private var sendTasks: [SendTask] {
        get {
            let value = objc_getAssociatedObject(self, &ChatMsgSendService.sendTasksKey) as? [SendTask]
            return value ?? []
        }
        set {
            objc_setAssociatedObject(self, &ChatMsgSendService.sendTasksKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    func addTask(chatId: String, eventId: String, task: Task<(), Never>) {
        lock.lock()
        defer { lock.unlock() }
        let sendTask = SendTask(chatId: chatId, eventId: eventId, task: task)
        sendTasks.append(sendTask)
    }

    func cancelTask(chatId: String) {
        lock.lock()
        defer { lock.unlock() }
        ChatILog("ChatMsgSend cancelTask chatId: \(chatId)")
        for sendTask in sendTasks where sendTask.chatId == chatId {
            sendTask.task.cancel()
        }
        sendTasks.removeAll { $0.chatId == chatId }
    }

    func cancelTask(eventId: String) {
        lock.lock()
        defer { lock.unlock() }
        ChatILog("ChatMsgSend cancelTask eventId: \(eventId)")
        if let sendTask = sendTasks.first(where: { $0.eventId == eventId }) {
            sendTask.task.cancel()
        }
        sendTasks.removeAll { $0.eventId == eventId }
    }

    /// Cancels all tasks; usually called on logout
    func cancelAllTasks() {
        lock.lock()
        defer { lock.unlock() }
        ChatILog("ChatMsgSend cancelAllTasks")
        for sendTask in sendTasks {
            sendTask.task.cancel()
        }
        sendTasks.removeAll()
    }
}
