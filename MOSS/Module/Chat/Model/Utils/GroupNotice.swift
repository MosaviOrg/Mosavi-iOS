//
//  GroupNotice.swift
//  MOSS
//

struct GroupNotice {
    struct Notice: Codable {
        let content: String
        let author: String
        let createdAt: Int64
    }

    static func decodeNotice(from jsonString: String) -> Notice? {
        if jsonString.isEmpty {
            return nil
        }
        let jsonData = jsonString.data(using: .utf8)!
        let decoder = JSONDecoder()
        do {
            let notice = try decoder.decode(Notice.self, from: jsonData)
            return notice
        } catch {
            return nil
        }
    }
}
