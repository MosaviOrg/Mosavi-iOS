//
//  SearchApiRequest.swift
//  MOSS
//

/// Aggregated search request parameters
struct SearchAggregateRequestParams {
    let keyword: String
    let page: Int
    let pageSize: Int

    init(
        keyword: String,
        page: Int = 1,
        pageSize: Int = 20
    ) {
        self.keyword = keyword
        self.page = page
        self.pageSize = pageSize
    }

    var queryParameters: [String: Any] {
        [
            "keyword": keyword,
            "page": page,
            "pageSize": pageSize
        ]
    }
}

/// Paged channel search request parameters
struct SearchChannelsPageRequestParams {
    let keyword: String
    let page: Int
    let pageSize: Int
    let scope: SearchChannelScope

    init(
        keyword: String,
        page: Int = 1,
        pageSize: Int = 20,
        scope: SearchChannelScope = .unjoined
    ) {
        self.keyword = keyword
        self.page = page
        self.pageSize = pageSize
        self.scope = scope
    }

    var queryParameters: [String: Any] {
        [
            "keyword": keyword,
            "scope": scope.rawValue,
            "page": page,
            "pageSize": pageSize
        ]
    }
}

/// Paged search request parameters
struct SearchPageRequestParams {
    let keyword: String
    let page: Int
    let pageSize: Int
    let mode: SearchChannelMemberMode?

    init(
        keyword: String,
        page: Int = 1,
        pageSize: Int = 20,
        mode: SearchChannelMemberMode? = nil
    ) {
        self.keyword = keyword
        self.page = page
        self.pageSize = pageSize
        self.mode = mode
    }

    var queryParameters: [String: Any] {
        var parameters: [String: Any] = [
            "keyword": keyword,
            "page": page,
            "pageSize": pageSize
        ]
        if let mode {
            parameters["mode"] = mode.rawValue
        }
        return parameters
    }
}
