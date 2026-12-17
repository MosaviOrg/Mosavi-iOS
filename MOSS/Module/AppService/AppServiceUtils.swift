//
//  AppServiceUtils.swift
//  MOSS
//

import MossClientCore

func APPILog(_ str: String) {
    MSLogger.info("📱📱📱 \(str)", category: .app)
}

func APPELog(_ str: String) {
    MSLogger.error("📱📱📱 \(str)", category: .app)
}
