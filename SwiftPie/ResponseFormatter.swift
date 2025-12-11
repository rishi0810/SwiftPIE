//
//  ResponseFormatter.swift
//  SwiftPie
//
//  Created by Rishi Raj on 11/12/25.
//

import Foundation
import SwiftUI

enum ResponseType {
    case json
    case html
    case text
    case binary
}

class ResponseFormatter {
    /// Process response body on background thread for performance
    static func formatResponseBody(_ response: HTTPResponse) async -> (String, ResponseType, AttributedString?) {
        // Offload heavy processing to background thread
        return await Task.detached(priority: .userInitiated) {
            var output = ""
            var responseType: ResponseType = .text
            
            if let contentType = response.contentType?.lowercased() {
                if contentType.contains("application/json") {
                    output = formatJSON(response.data)
                    responseType = .json
                } else if contentType.contains("text/html") {
                    output = formatHTML(response.data)
                    responseType = .html
                } else if contentType.contains("text/") {
                    output = formatPlainText(response.data)
                    responseType = .text
                } else {
                    output = formatBinary(response.data)
                    responseType = .binary
                }
            } else {
                // Try to detect JSON
                if let _ = try? JSONSerialization.jsonObject(with: response.data) {
                    output = formatJSON(response.data)
                    responseType = .json
                } else if let text = String(data: response.data, encoding: .utf8) {
                    output = text
                    responseType = .text
                } else {
                    output = formatBinary(response.data)
                    responseType = .binary
                }
            }
            
            return (output, responseType, nil)
        }.value
    }
    
    /// Apply syntax highlighting on background thread
    static func applySyntaxHighlighting(text: String, type: ResponseType) async -> AttributedString? {
        switch type {
        case .json:
            return await SyntaxHighlighter.highlightJSON(text)
        case .html:
            return await SyntaxHighlighter.highlightHTML(text)
        default:
            return nil
        }
    }
    
    static func formatHeaders(_ headers: [String: String]) -> String {
        var output = ""
        for (key, value) in headers.sorted(by: { $0.key < $1.key }) {
            output += "\(key): \(value)\n"
        }
        return output
    }
    
    static func formatStatusLine(_ response: HTTPResponse) -> String {
        return "HTTP/1.1 \(response.statusCode) \(response.statusText)"
    }
    
    private static func formatJSON(_ data: Data) -> String {
        guard let jsonObject = try? JSONSerialization.jsonObject(with: data),
              let prettyData = try? JSONSerialization.data(withJSONObject: jsonObject, options: [.prettyPrinted, .sortedKeys]),
              let prettyString = String(data: prettyData, encoding: .utf8) else {
            return String(data: data, encoding: .utf8) ?? "Unable to parse JSON"
        }
        return prettyString
    }
    
    private static func formatHTML(_ data: Data) -> String {
        guard let htmlString = String(data: data, encoding: .utf8) else {
            return "Unable to decode HTML"
        }
        return htmlString
    }
    
    private static func formatPlainText(_ data: Data) -> String {
        return String(data: data, encoding: .utf8) ?? "Unable to decode text"
    }
    
    private static func formatBinary(_ data: Data) -> String {
        return "Binary data (\(data.count) bytes)\n\nHex preview:\n" + 
               data.prefix(256).map { String(format: "%02x", $0) }.joined(separator: " ")
    }
}
