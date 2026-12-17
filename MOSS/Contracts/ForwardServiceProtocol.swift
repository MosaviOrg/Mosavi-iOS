//
//  ForwardServiceProtocol.swift
//  MOSS
//

import MossKit

protocol ForwardServiceProtocol: MSServiceProtocol {
    /// Sharing from outside the app; navigates to the forward page
    func presentShareForwardPage()
}

var ForwardServiceInstance: ForwardServiceProtocol {
    return ServiceCenter.shared.getServiceInstance(ForwardServiceProtocol.self)!
}
