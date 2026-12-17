//
//  HttpURLRegexTests.swift
//  MOSS
//

import MossKit
import XCTest

final class HttpURLRegexTests: XCTestCase {
    var urlRegexPattern: String {
        HTTP_URL_REGEX_STRING
    }

    var HTTP_URL_REGEX: NSRegularExpression! {
        try? NSRegularExpression(pattern: urlRegexPattern, options: [.caseInsensitive])
    }

    func testHttpURLRegex() throws {
        try testURLExtraction("访问 https://www.example.com 获取更多信息。", ["https://www.example.com"])
        try testURLExtraction(
            "多个URL: http://www.example.org http://example.org 和 www.test.com 以及 https://api.example.com/data?id=123#section",
            ["http://www.example.org", "http://example.org", "www.test.com", "https://api.example.com/data?id=123#section"]
        )
        try testURLExtraction("这是没有URL的文本", [])
        try testURLExtraction(
            "带有特殊字符的URL: https://example.com/path_(test)?query=value&param=test#fragment",
            ["https://example.com/path_(test)?query=value&param=test#fragment"]
        )
        try testURLExtraction("URL结尾有标点符号: 访问https://www.example.com.", ["https://www.example.com"])
        try testURLExtraction("错误的URL: wwwwwwwwww asdf", [])
        try testURLExtraction("边界匹配，前缀http://example.com后缀 前缀user@example.com后缀", ["http://example.com"])
        // try testURLExtraction("链接后面跟随中文http://example.com/abc后缀 前缀", ["http://example.com/abc后缀"])
        try testURLExtraction("查询参数 https://example.com?query=abc&value=123", ["https://example.com?query=abc&value=123"])
        try testURLExtraction("有路径的URL: https://example.co/path", ["https://example.co/path"])
        try testURLExtraction("直接带查询参数的URL: https://example.co?query=value", ["https://example.co?query=value"])
        try testURLExtraction("同时有路径和查询参数的URL: https://example.co/path?query=value", ["https://example.co/path?query=value"])
        try testURLExtraction(
            "单字母域名 https://x.example/user/status/1234567890123456789?s=46&t=_AbCdEf123",
            ["https://x.example/user/status/1234567890123456789?s=46&t=_AbCdEf123"]
        )
        try testURLExtraction("带括号的 (https://example.com/test)", ["https://example.com/test"])
        try testURLExtraction("大小写混合 HTTPS://Example.COM/Path", ["HTTPS://Example.COM/Path"])
        // try testURLExtraction("带有端口号的 URL http://example.com:8080/path", ["http://example:8080/path"])
        try testURLExtraction("带有子域名的 URL http://sub.domain.example.com/path", ["http://sub.domain.example.com/path"])
        try testURLExtraction("IP 地址 URL http://192.168.1.1/path", ["http://192.168.1.1/path"])
        try testURLExtraction("本地地址 URL http://localhost/", ["http://localhost/"])
    }

    func testURLExtraction(_ text: String, _ expectedURLs: [String]) throws {
        let foundURLs = findURLs(in: text)
        XCTAssertEqual(foundURLs, expectedURLs)
    }

    func findURLs(in text: String) -> [String] {
        let nsString = text as NSString
        let matches = HTTP_URL_REGEX.matches(in: text, options: [], range: NSRange(location: 0, length: nsString.length))

        return matches.map { match in
            return nsString.substring(with: match.range)
        }
    }
}
