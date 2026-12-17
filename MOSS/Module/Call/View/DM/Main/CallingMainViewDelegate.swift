//
//  CallingMainViewDelegate.swift
//  MOSS
//

import Foundation

protocol CallingMainViewDelegate: AnyObject {

    @MainActor func switchMainViewDisplayType()

    func mainViewCancelCall()

    func mainViewAcceptCall()

    func mainViewSwitchCameraPosition()

    func mainViewEnableMicro(enable: Bool)

    func mainViewEnableCamera(enable: Bool)

    func mainViewSoundClicked()
}
