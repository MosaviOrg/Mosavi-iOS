//
//  ForwardService+Protocol.swift
//  MOSS
//

import MossKit

extension ForwardService: ForwardServiceProtocol {

    func presentShareForwardPage() {
        guard let data = loadExtensionSharedData() else {
            return
        }
        presentForwardPage(data)
    }
}
