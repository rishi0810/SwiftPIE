//
//  SyntaxHighlighter.swift
//  SwiftPie
//
//  Created by Rishi Raj on 11/12/25.
//

import SwiftUI

struct SyntaxHighlighter {
    // Maximum characters to highlight to prevent performance issues
    private static let maxHighlightLength = 50_000
    
    /// Fast JSON coloring using regex - optimized for performance
    static func highlightJSON(_ jsonString: String) async -> AttributedString {
        // Truncate if too large
        let truncated = jsonString.count > maxHighlightLength
        let workingString = truncated ? String(jsonString.prefix(maxHighlightLength)) : jsonString
        
        return await Task.detached(priority: .userInitiated) {
            var attributed = AttributedString(workingString)
            
            // Define colors for macOS
            let keyColor = Color(red: 0.85, green: 0.45, blue: 0.45) // Pinkish for keys
            let stringColor = Color(red: 0.45, green: 0.85, blue: 0.45) // Greenish for strings
            let numberColor = Color(red: 0.45, green: 0.65, blue: 1.0) // Blue for numbers
            let boolColor = Color(red: 1.0, green: 0.65, blue: 0.25) // Orange for booleans
            let nullColor = Color(red: 0.65, green: 0.65, blue: 0.65) // Gray for null
            
            // Optimized regex patterns - order matters for performance
            let patterns: [(pattern: String, color: Color)] = [
                (#""[^"]*"\s*:"#, keyColor),           // Keys (most common)
                (#":\s*"[^"]*""#, stringColor),        // String values
                (#"\b\d+\.?\d*\b"#, numberColor),      // Numbers
                (#"\b(true|false)\b"#, boolColor),     // Booleans
                (#"\bnull\b"#, nullColor)              // Null
            ]
            
            for (pattern, color) in patterns {
                if let regex = try? NSRegularExpression(pattern: pattern, options: []) {
                    let nsString = workingString as NSString
                    let matches = regex.matches(in: workingString, range: NSRange(location: 0, length: nsString.length))
                    
                    for match in matches {
                        if let range = Range(match.range, in: workingString),
                           let attributedRange = attributed.range(of: String(workingString[range])) {
                            attributed[attributedRange].foregroundColor = color
                        }
                    }
                }
            }
            
            if truncated {
                attributed.append(AttributedString("\n\n... (content truncated for performance)"))
            }
            
            return attributed
        }.value
    }
    
    /// Fast HTML coloring using regex - optimized for performance
    static func highlightHTML(_ htmlString: String) async -> AttributedString {
        // Truncate if too large
        let truncated = htmlString.count > maxHighlightLength
        let workingString = truncated ? String(htmlString.prefix(maxHighlightLength)) : htmlString
        
        return await Task.detached(priority: .userInitiated) {
            var attributed = AttributedString(workingString)
            
            // Define colors for macOS
            let tagColor = Color(red: 0.45, green: 0.65, blue: 1.0) // Blue for tags
            let attributeColor = Color(red: 0.85, green: 0.45, blue: 0.45) // Pinkish for attributes
            let stringColor = Color(red: 0.45, green: 0.85, blue: 0.45) // Greenish for strings
            
            // Optimized regex patterns
            let patterns: [(pattern: String, color: Color)] = [
                (#"</?[a-zA-Z][^>]*>"#, tagColor),           // Tags
                (#"\b[a-zA-Z-]+="#, attributeColor),         // Attributes
                (#""[^"]*""#, stringColor),                  // String values (double quotes)
                (#"'[^']*'"#, stringColor)                   // String values (single quotes)
            ]
            
            for (pattern, color) in patterns {
                if let regex = try? NSRegularExpression(pattern: pattern, options: []) {
                    let nsString = workingString as NSString
                    let matches = regex.matches(in: workingString, range: NSRange(location: 0, length: nsString.length))
                    
                    for match in matches {
                        if let range = Range(match.range, in: workingString),
                           let attributedRange = attributed.range(of: String(workingString[range])) {
                            attributed[attributedRange].foregroundColor = color
                        }
                    }
                }
            }
            
            if truncated {
                attributed.append(AttributedString("\n\n... (content truncated for performance)"))
            }
            
            return attributed
        }.value
    }
}
