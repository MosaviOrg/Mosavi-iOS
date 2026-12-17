//
//  MomentsDefines.swift
//  MOSS
//

import MossKit
import MossClientCore

func MMILog(_ str: String) {
    MSLogger.info("🖼️🖼️🖼️ \(str)", category: .moments)
}

func MMELog(_ str: String) {
    MSLogger.error("🖼️🖼️🖼️ \(str)", category: .moments)
}

func MMDLog(_ str: String) {
    MSLogger.debug("🖼️🖼️🖼️ \(str)", category: .moments)
}
