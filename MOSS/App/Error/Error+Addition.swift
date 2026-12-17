//
//  Error+Addition.swift
//  MOSS
//

import MossClientUI
import MossClientNet

extension Error {
    var mossApiCode: MossApiCode? {
        guard let apiServiceError = self as? ApiServiceError else {
            return nil
        }
        return MossApiCode(rawValue: apiServiceError.code)
    }

    public func showApiErrorToast(from: UIViewController? = nil) {
        if let error = self as? ApiServiceError {
            var title = "Error Code: "
            title += "\(error.code)"
            switch error {
            case .requestError(let code, let msg):
                if let responseCode = MossApiCode(rawValue: code) {
                    title += ("\n" + responseCode.description)
                } else {
                    title += ("\n" + msg)
                }
                MSAlert.showErrorToast(from: from, title: title)
            case .parseError(let error):
                title += ("\n" + (error.map { "\($0)" } ?? "toast_network_error".localized))
                MSAlert.showErrorToast(from: from, title: title)
            case .systemUpdateError(let msg):
                title += ("\n" + (msg ?? "service_general_system_maintenance_title".localized))
                MSAlert.showErrorToast(from: from, title: title)
            case .timedout(let error):
                title += "\n" + (error?.localizedDescription ?? "toast_network_error".localized)
                MSAlert.showErrorToast(from: from, title: title)
            case .notConnected(let error):
                title += ("\n" + (error?.localizedDescription ?? "toast_network_error".localized))
                MSAlert.showErrorToast(from: from, title: title)
            case .emptyResponseData:
                MSAlert.showErrorToast(from: from, title: title)
            case .statusCodeError:
                title += ("\n" + error.localizedDescription)
                MSAlert.showErrorToast(from: from, title: title)
            }
            return
        }
        // The code below lets any error display its message,
        // custom error types should conform: enum CustomError: LocalizedError, and set errorDescription
        let errorMsg = self.localizedDescription
        if !errorMsg.isEmpty {
            MSAlert.showErrorToast(from: from, title: errorMsg)
            return
        }

        MSAlert.showNetworkErrorToast(from: from)
    }
}
