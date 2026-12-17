//
//  MomentsPublishViewModel+Media.swift
//  MOSS
//

import HXPhotoPicker

extension MomentsPublishViewModel {
    struct Media {
        let localIdentifier: String
        let asset: AssetURLResult
        let size: CGSize
    }

    // MARK: - Asset Management

    /// Adds a PhotoAsset after capturing or picking from the album
    func appendAsset(_ asset: PhotoAsset) async {
        do {
            var result: AssetURLResult?
            switch asset.mediaType {
            case .photo:
                if let imageAsset = asset.localImageAsset, let imageURL = imageAsset.imageURL {
                    result = AssetURLResult(url: imageURL,
                                            urlType: .local,
                                            mediaType: .photo)
                }
            case .video:
                if let videoAsset = asset.localVideoAsset {
                    result = AssetURLResult(url: videoAsset.videoURL,
                                            urlType: .local,
                                            mediaType: .video)
                }
            }
            if result == nil {
                result = try await asset.object()
            }
            guard let result else {
                throw MomentsPublishError.localAssetEmpty
            }
            let media = Media(
                localIdentifier: asset.localAssetIdentifier,
                asset: result,
                size: asset.imageSize
            )
            mediaList.append(media)
            MMILog("MomentsPublishViewModel appendAsset: \(media.asset)")
            delegate?.viewModelDidUpdate(self)
        } catch {
            MMELog("MomentsPublishViewModel appendAsset error: \(error)")
        }
    }

    /// Adds multiple PhotoAssets
    func appendAssets(_ assets: [PhotoAsset]) async {
        do {
            for asset in assets {
                let result: AssetURLResult = try await asset.object()
                let media = Media(
                    localIdentifier: asset.localAssetIdentifier,
                    asset: result,
                    size: asset.imageSize
                )
                self.mediaList.append(media)
                MMILog("MomentsPublishViewModel appendAssets: \(media.asset)")
            }
            delegate?.viewModelDidUpdate(self)
        } catch {
            MMELog("MomentsPublishViewModel appendAssets error: \(error)")
        }
    }

    /// Deletes the asset at the given index
    func removeAsset(at index: Int) {
        guard index >= 0 && index < mediaList.count else { return }
        MMILog("MomentsPublishViewModel removeAsset at index: \(index)")
        mediaList.remove(at: index)
        delegate?.viewModelDidUpdate(self)
    }

    func moveAssets(from source: Int, to destination: Int) {
        guard source != destination else { return }
        guard source >= 0, source < mediaList.count,
              destination >= 0, destination < mediaList.count else { return }

        MMILog("MomentsPublishViewModel moveAssets from \(source) to \(destination)")

        let moved = mediaList.remove(at: source)
        // After removal, destination index shifts left if moving forward
        let adjusted = source < destination ? destination - 1 : destination
        mediaList.insert(moved, at: adjusted)
        delegate?.viewModelDidUpdate(self)
    }
}
