//
//  SearchApiBase.swift
//  MOSS
//

/// Search highlight range
struct SearchHighlightRange: Codable {
    let start: Int
    let end: Int
}

/// Display fields of a search hit
enum SearchHighlightField: String, Codable {
    case alias
    case name
}

/// Search highlight info
struct SearchHighlight: Codable {
    let field: SearchHighlightField
    let ranges: [SearchHighlightRange]
}

/// Channel search scope
enum SearchChannelScope: String, Codable {
    case unjoined
}

/// Channel member search mode
enum SearchChannelMemberMode: String, Codable {
    case hiddenOnly = "hidden_only"
    case nonHidden = "non_hidden"
}
