//
//  MSLogger+Configuration.swift
//  MOSS
//

import MossClientCore

extension MSLogger {
    /// Keeps the log output behavior of each build configuration for the main app and extensions.
    static func configureForCurrentBuild() {
#if DEBUG
        mode = .console
#else
        mode = .file
#endif
    }
}
