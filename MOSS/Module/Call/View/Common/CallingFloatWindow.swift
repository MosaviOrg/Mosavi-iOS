//
//  CallingFloatWindow.swift
//  MOSS
//

import Foundation
import MossKit

class CallingFloatWindow: UIWindow {
    init() {
        super.init(frame: .init(origin: .zero, size: SCREEN_SIZE))
        // Under the Scene lifecycle, the call floating window must be associated with the main window's scene to be shown.
        windowScene = UIApplication.mainWindow()?.windowScene
        windowLevel = .statusBar + 1
        isHidden = false
        backgroundColor = .clear
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var currentView: UIView?

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let frame = currentView?.frame, frame.contains(point) {
            return super.hitTest(point, with: event)
        }
        return nil
    }
}
