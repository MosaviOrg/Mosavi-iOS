//
//  MossApiService+Link.swift
//  MOSS
//

import MossClientNet

extension MossApiService {
    /// Invite link preview
    func previewByLinkCode(
        params: LinkPreviewByCodeRequestParams
    ) async throws -> LinkPreviewResponseData {
        let api = MossLinkApi(type: .previewByLinkCode(params: params))
        let data: LinkPreviewResponseData = try await fetchData(api)
        return data
    }

    /// QR code scheme validation
    func previewQRCode(params: QRCodePreviewRequestParams) async throws {
        let api = MossLinkApi(type: .previewQRCode(params: params))
        try await execute(api)
    }
}
