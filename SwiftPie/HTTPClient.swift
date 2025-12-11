//
//  HTTPClient.swift
//  SwiftPie
//
//  Created by Rishi Raj on 11/12/25.
//

import Foundation

enum HTTPMethod: String, CaseIterable, Identifiable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
    case patch = "PATCH"
    case head = "HEAD"
    case options = "OPTIONS"
    
    var id: String { rawValue }
}

struct HTTPHeader: Identifiable, Codable {
    let id: UUID
    var key: String
    var value: String
    var enabled: Bool
    
    init(id: UUID = UUID(), key: String, value: String, enabled: Bool = true) {
        self.id = id
        self.key = key
        self.value = value
        self.enabled = enabled
    }
}

struct HTTPResponse {
    let statusCode: Int
    let headers: [String: String]
    let data: Data
    let contentType: String?
    let responseTime: TimeInterval // in seconds
    
    var statusText: String {
        HTTPURLResponse.localizedString(forStatusCode: statusCode)
    }
    
    var responseTimeMs: String {
        String(format: "%.2f ms", responseTime * 1000)
    }
}

enum HTTPClientError: Error {
    case invalidURL
    case networkError(Error)
    case invalidResponse
    
    var localizedDescription: String {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid response from server"
        }
    }
}

class HTTPClient {
    static let shared = HTTPClient()
    
    private init() {}
    
    func makeRequest(
        url: String,
        method: HTTPMethod,
        headers: [HTTPHeader]
    ) async throws -> HTTPResponse {
        guard let url = URL(string: url.trimmingCharacters(in: .whitespaces)) else {
            throw HTTPClientError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        
        // Add headers
        for header in headers where header.enabled {
            request.setValue(header.value, forHTTPHeaderField: header.key)
        }
        
        // Start timing
        let startTime = CFAbsoluteTimeGetCurrent()
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // End timing
            let endTime = CFAbsoluteTimeGetCurrent()
            let responseTime = endTime - startTime
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw HTTPClientError.invalidResponse
            }
            
            var responseHeaders: [String: String] = [:]
            for (key, value) in httpResponse.allHeaderFields {
                if let key = key as? String, let value = value as? String {
                    responseHeaders[key] = value
                }
            }
            
            let contentType = httpResponse.value(forHTTPHeaderField: "Content-Type")
            
            return HTTPResponse(
                statusCode: httpResponse.statusCode,
                headers: responseHeaders,
                data: data,
                contentType: contentType,
                responseTime: responseTime
            )
        } catch {
            throw HTTPClientError.networkError(error)
        }
    }
}
