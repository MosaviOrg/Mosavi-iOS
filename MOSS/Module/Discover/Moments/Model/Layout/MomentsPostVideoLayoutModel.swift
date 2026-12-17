//
//  MomentsPostVideoLayoutModel.swift
//  MOSS
//

import MossClientDB

class MomentsPostVideoLayoutModel {

    static let minWH: CGFloat = 150.0
    static let maxWH: CGFloat = 210.0

    var videoWidth: CGFloat = minWH
    var videoHeight: CGFloat = maxWH

    var height: CGFloat {
        return videoHeight
    }

    func calculateVideoSize(for videoInfo: [MomentsPostMediaItem.VideoInfo]) {
        guard let firstVideoInfo = videoInfo.first else {
            videoWidth = 0
            videoHeight = 0
            return
        }

        let width = CGFloat(firstVideoInfo.width)
        let height = CGFloat(firstVideoInfo.height)
        let aspectRatio = width / height

        if aspectRatio >= 1 {
            // Wide video
            videoWidth = Self.maxWH
            videoHeight = Self.minWH
        } else {
            // Tall video
            videoHeight = Self.maxWH
            videoWidth = Self.minWH
        }
    }
}
