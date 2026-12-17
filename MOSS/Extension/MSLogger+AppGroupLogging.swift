//
//  MSLogger+AppGroupLogging.swift
//  MOSS
//

import Foundation
import MossClientCore
import Logger
import OSLog
import CocoaLumberjack

private let appGroupLoggingLock = NSLock()
private var appGroupFileLogger: DDFileLogger?

extension MSLogger {

    /// Returns the log directory of the current App Group.
    static var appGroupLogPath: URL? {
        let groupName = GROUP_NAME
        guard let appGroupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupName) else {
            return nil
        }
        let logDirectory = appGroupURL.appendingPathComponent("Logs", isDirectory: true)
        return logDirectory
    }

    static func setupAppGroupLogging() {
        configureForCurrentBuild()
        appGroupLoggingLock.lock()
        defer { appGroupLoggingLock.unlock() }

        guard appGroupFileLogger == nil else {
            return
        }
        guard let logDirectory = appGroupLogPath else {
            osLog(category: .extension)
                .error("Failed to access App Group log directory")
            return
        }

        // Initialize the Logger's built-in default file logger first, then switch everything to the App Group,
        // so the first log write does not add the extension's private sandbox logger back.
        _ = Log.shared
        let fileManager = DDLogFileManagerDefault(logsDirectory: logDirectory.path)
        let fileLogger = DDFileLogger(logFileManager: fileManager)
        fileLogger.rollingFrequency = 60 * 60 * 24
        fileLogger.logFileManager.maximumNumberOfLogFiles = 7

        DDLog.removeAllLoggers()
        DDLog.add(fileLogger)
        appGroupFileLogger = fileLogger
    }
}
