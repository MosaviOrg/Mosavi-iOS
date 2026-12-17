//
//  MossLinkApi.swift
//  MOSS
//

import MossClientNet
import Moya

final class MossLinkApi: EncryptedMossApiTarget {
    enum ApiType {
        case previewByLinkCode(params: LinkPreviewByCodeRequestParams)
        case previewQRCode(params: QRCodePreviewRequestParams)
    }

    let type: ApiType

    init(type: ApiType) {
        self.type = type
    }

    override var path: String {
        switch type {
        case .previewByLinkCode:
            return "/api/v1/links/preview"
        case .previewQRCode:
            return "/api/v1/qrcode/preview"
        }
    }

    override var method: Moya.Method {
        switch type {
        case .previewByLinkCode:
            return .get
        case .previewQRCode:
            return .post
        }
    }

    override var task: Moya.Task {
        switch type {
        case .previewByLinkCode(let params):
            return .requestParameters(
                parameters: params.queryParameters,
                encoding: URLEncoding.queryString
            )
        case .previewQRCode(let params):
            return .requestJSONEncodable(params)
        }
    }
}
