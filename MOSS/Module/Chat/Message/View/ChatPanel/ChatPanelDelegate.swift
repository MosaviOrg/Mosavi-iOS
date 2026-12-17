//
//  ChatPanelDelegate.swift
//  MOSS
//

import Foundation

protocol ChatPanelDelegate: AnyObject {
    func chatPanelWillShow(panel: any ChatPanelProtocol, animated: Bool)
    func chatPanelDidShow(panel: any ChatPanelProtocol, animated: Bool)
    func chatPanelWillHide(panel: any ChatPanelProtocol, animated: Bool)
    func chatPanelDidHide(panel: any ChatPanelProtocol, animated: Bool)

    func chatPanel(panel: any ChatPanelProtocol, didChangedHeight height: CGFloat)
}

extension ChatPanelDelegate {
    func chatPanelWillShow(panel: any ChatPanelProtocol, animated: Bool) {}
    func chatPanelDidShow(panel: any ChatPanelProtocol, animated: Bool) {}
    func chatPanelWillHide(panel: any ChatPanelProtocol, animated: Bool) {}
    func chatPanelDidHide(panel: any ChatPanelProtocol, animated: Bool) {}

    func chatPanel(panel: any ChatPanelProtocol, didChangedHeight height: CGFloat) {}
}
