//
//  ChatDefines.swift
//  MOSS
//

import MossKit
import MossClientCore

func ChatILog(_ str: String) {
    MSLogger.info("☁️☁️☁️ \(str)", category: .chat)
}

func ChatELog(_ str: String) {
    MSLogger.error("☁️☁️☁️ \(str)", category: .chat)
}

func ChatDLog(_ str: String) {
    MSLogger.debug("☁️☁️☁️ \(str)", category: .chat)
}
