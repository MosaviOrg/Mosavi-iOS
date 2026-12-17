//
//  MomentsService+Protocol.swift
//  MOSS
//

import MossClientDB
import MossKit
import MossNostrKit

extension MomentsService: MomentsServiceProtocol {

    /// Keeps a cached square page; reused directly when re-entering within 3 minutes
    static var squareVC: MomentsSquareViewController?

    func configService(old: KeyPair?, new: KeyPair?) {
        if old != nil {
            clear()
        }
        if let new {
            build(keyPair: new)
        }
    }

    func pushSquarePage() {
        Task { @MainActor in
            do {
                try await updateAllRelationsIfNeeded()

                if let squareVC = Self.squareVC {
                    let lastTime = squareVC.lastPopVCTime
                    let currentTime = Date().timeIntervalSince1970
                    let timeDiff = Int(currentTime - lastTime)
                    if timeDiff < AppSettings.Moments.squarePageCacheDuration {
                        MMILog("MomentsService pushSquarePage use cache, timeDiff: \(timeDiff)s")
                        topNav?.pushViewController(squareVC, animated: true)
                        return
                    } else {
                        MMILog("MomentsService pushSquarePage cache expired, timeDiff: \(timeDiff)s")
                        Self.squareVC = nil
                    }
                }

                let squareVC = MomentsSquareViewController()
                topNav?.pushViewController(squareVC, animated: true)
                Self.squareVC = squareVC
            } catch {
                MMILog("MomentsService pushSquarePage error: \(error)")
            }
        }
    }

    func pushUserMomentsPage(pubkey: String) {
        Task { @MainActor in
            do {
                try await updateAllRelationsIfNeeded()

                let userMomentsVC = UserMomentsViewController(pubkey: pubkey)
                topNav?.pushViewController(userMomentsVC, animated: true)
            } catch {
                // do nothing
            }
        }
    }

    func fetchMomentsPriview(pubkey: String) async -> [MomentsPostMediaItem] {
        do {
            let result = try await apiService?.fetchMomentsPreview(pubkey: pubkey)
            MMILog("fetchMomentsPriview pubkey: \(pubkey) success")
            return result?.mediaList ?? []
        } catch {
            MMILog("fetchMomentsPriview pubkey: \(pubkey) failed error: \(error)")
            return []
        }
    }

    func getUnreadInteractionCount() -> Int? {
        return subscriber?.interactionData?.count
    }

    var hasNewPost: Bool {
        return subscriber?.newPost == nil ? false : true
    }

    func onServiceInit() {}
}
