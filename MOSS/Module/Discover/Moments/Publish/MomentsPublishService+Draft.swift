//
//  MomentsPublishService+Draft.swift
//  MOSS
//

import MossClientDB
import MossKit
import HXPhotoPicker

extension MomentsPublishService {

    /// Enter publishing from camera / album and save a draft
    func savePhotoDraft(photoAssets: [PhotoAsset]) async {
        var mediaList: [MomentsDraftModel.Media] = []
        for photoAsset in photoAssets {
            let type: MomentsDraftModel.MediaType
            switch photoAsset.mediaType {
            case .photo:
                type = .photo
            case .video:
                type = .video
            }
            let result: AssetURLResult? = try? await photoAsset.object()
            if let result {
                let fullPath = result.url.path
                let relativePath = FileManager.getRelativePath(fullPath)
                let image = MomentsDraftModel.Media(
                    type: type,
                    localIdentifier: photoAsset.localAssetIdentifier,
                    localPath: relativePath,
                    size: photoAsset.imageSize
                )
                mediaList.append(image)
            } else {
                let image = MomentsDraftModel.Media(
                    type: type,
                    localIdentifier: photoAsset.localAssetIdentifier,
                    localPath: nil,
                    size: photoAsset.imageSize
                )
                mediaList.append(image)
            }
        }
        let draft = MomentsDraftModel(content: nil, mediaList: mediaList)
        self.publishInitDraft = draft
    }

    static var DRAFT_KEY: String {
        return "MOSS_MomentsDraft"
    }

    static func loadDraft() -> MomentsDraftModel? {
        let cache = KeyValueCache.shared
        guard let draftData = cache.data(forKey: DRAFT_KEY) else {
            return nil
        }
        do {
            let draft = try JSONDecoder().decode(MomentsDraftModel.self, from: draftData)
            return draft
        } catch {
            MMELog("MomentsPublishService loadDraft error: \(error)")
            return nil
        }
    }

    static func saveDraft(_ draft: MomentsDraftModel) {
        do {
            let draftData = try JSONEncoder().encode(draft)
            let cache = KeyValueCache.shared
            cache.setObject(draftData, forKey: DRAFT_KEY)
        } catch {
            MMELog("MomentsPublishService saveDraft error: \(error)")
        }
    }

    static func deleteDraft() {
        let cache = KeyValueCache.shared
        cache.removeObject(forKey: DRAFT_KEY)
        MMILog("MomentsPublishService deleteDraft")
    }
}
