//
//  SceneDelegate.swift
//  MOSS
//

import UIKit
import MossKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var hasEnteredForeground = false

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        // After Main.storyboard creates the scene's window, set the launch window and the Mac window size.
        window?.frame = windowScene.coordinateSpace.bounds
        (UIApplication.shared.delegate as? AppDelegate)?.window = window
        window?.makeKeyAndVisible()
        if UIDevice.isMac {
            let scale = UIScreen.main.scale
            let width = 800 * scale, height = 500 * scale
            window?.frame = .init(x: 0, y: 0, width: width, height: height)
            windowScene.sizeRestrictions?.minimumSize = CGSize(width: width, height: height)
            windowScene.sizeRestrictions?.maximumSize = CGSize(width: width, height: height)
        }

        // The URL for a cold launch is passed via the connection options and does not trigger scene(_:openURLContexts:) again.
        for context in connectionOptions.urlContexts {
            _ = (UIApplication.shared.delegate as? AppDelegate)?.handleOpenURL(context.url)
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        APPILog("--- App sceneDidDisconnect ---")
        // When the scene disconnects, if a call is in progress, hang up and clean up local state.
        let callService = ChatCallServiceInstance
        if callService.checkInCalling() {
            // Reuses the active end-call flow; if a callID exists, sends the hang-up request and cleans up media and local state.
            callService.endCurrentCall()
        }

        let appDelegate = UIApplication.shared.delegate as? AppDelegate
        if appDelegate?.window === window {
            appDelegate?.window = nil
        }
        window = nil
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        (UIApplication.shared.delegate as? AppDelegate)?.sceneDidBecomeActive()
    }

    func sceneWillResignActive(_ scene: UIScene) {
        (UIApplication.shared.delegate as? AppDelegate)?.sceneWillResignActive()
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Cold launch is already initialized in AppDelegate; the first foreground entry does not refresh the environment and token again.
        guard hasEnteredForeground else {
            hasEnteredForeground = true
            return
        }
        (UIApplication.shared.delegate as? AppDelegate)?.sceneWillEnterForeground()
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        (UIApplication.shared.delegate as? AppDelegate)?.sceneDidEnterBackground()
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        for context in URLContexts {
            _ = (UIApplication.shared.delegate as? AppDelegate)?.handleOpenURL(context.url)
        }
    }
}
