//
//  ContentView.swift
//  SwiftPie
//
//  Created by Rishi Raj on 11/12/25.
//

import SwiftUI

enum ResponseTab: String, CaseIterable {
    case body = "Body"
    case headers = "Headers"
}

struct ResponseHeaderRow: Identifiable {
    let id = UUID()
    let key: String
    let value: String
}

struct ContentView: View {
    @State private var url: String = "https://jsonplaceholder.typicode.com/posts/1"
    @State private var selectedMethod: HTTPMethod = .get
    @State private var headers: [HTTPHeader] = [
        HTTPHeader(key: "Content-Type", value: "application/json"),
        HTTPHeader(key: "User-Agent", value: "SwiftPie/1.0"),
        HTTPHeader(key: "Accept", value: "*/*"),
        HTTPHeader(key: "Accept-Encoding", value: "gzip, deflate, br"),
        HTTPHeader(key: "Connection", value: "keep-alive"),
        HTTPHeader(key: "Authorization", value: "", enabled: false)
    ]
    @State private var responseBody: String = ""
    @State private var responseHeaderRows: [ResponseHeaderRow] = []
    @State private var responseStatusLine: String = ""
    @State private var responseTime: String = ""
    @State private var highlightedBody: AttributedString? = nil
    @State private var selectedResponseTab: ResponseTab = .body
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil

    var body: some View {
        VStack(spacing: 0) {
            // Request Section
            VStack(alignment: .leading, spacing: 12) {
                Text("HTTP Request")
                    .font(.headline)
                
                // Method and URL
                HStack(spacing: 8) {
                    // Dropdown menu for HTTP method
                    Menu {
                        ForEach(HTTPMethod.allCases) { method in
                            Button(action: {
                                selectedMethod = method
                            }) {
                                HStack {
                                    Text(method.rawValue)
                                    if selectedMethod == method {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack {
                            Text(selectedMethod.rawValue)
                                .frame(width: 80, alignment: .leading)
                            Image(systemName: "chevron.down")
                                .font(.caption)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(NSColor.controlBackgroundColor))
                        .cornerRadius(6)
                    }
                    .menuStyle(.borderlessButton)
                    .frame(width: 120)
                    
                    TextField("Enter URL", text: $url)
                        .textFieldStyle(.roundedBorder)
                    
                    Button(action: sendRequest) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .controlSize(.small)
                                    .scaleEffect(0.8)
                            } else {
                                Text("Send")
                            }
                        }
                        .frame(width: 60, height: 20)
                    }
                    .disabled(isLoading || url.isEmpty)
                }
                
                // Headers Table
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Headers")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        
                        Spacer()
                        
                        Button(action: addHeader) {
                            Label("Add Header", systemImage: "plus.circle.fill")
                                .font(.caption)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Table(headers) {
                        TableColumn("") { header in
                            Toggle("", isOn: binding(for: header).enabled)
                                .labelsHidden()
                                .toggleStyle(.checkbox)
                        }
                        .width(40)
                        
                        TableColumn("Key") { header in
                            TextField("Key", text: binding(for: header).key)
                                .textFieldStyle(.plain)
                        }
                        .width(min: 150, ideal: 200)
                        
                        TableColumn("Value") { header in
                            TextField("Value", text: binding(for: header).value)
                                .textFieldStyle(.plain)
                        }
                        .width(min: 300)
                        
                        TableColumn("") { header in
                            Button(action: {
                                removeHeader(header)
                            }) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(.red)
                            }
                            .buttonStyle(.plain)
                        }
                        .width(30)
                    }
                    .frame(height: 180)
                }
                
                // Error Message
                if let error = errorMessage {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                    .padding(.vertical, 4)
                }
            }
            .padding()
            
            Divider()
            
            // Response Section
            VStack(alignment: .leading, spacing: 0) {
                // Response header with tabs
                HStack {
                    Text("Response")
                        .font(.headline)
                    
                    if !responseStatusLine.isEmpty {
                        Text("•")
                            .foregroundColor(.secondary)
                        Text(responseStatusLine)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        if !responseTime.isEmpty {
                            Text("•")
                                .foregroundColor(.secondary)
                            Text(responseTime)
                                .font(.caption)
                                .foregroundColor(.green)
                                .fontWeight(.medium)
                        }
                    }
                    
                    Spacer()
                    
                    // Tab picker
                    if !responseBody.isEmpty || !responseHeaderRows.isEmpty {
                        Picker("View", selection: $selectedResponseTab) {
                            ForEach(ResponseTab.allCases, id: \.self) { tab in
                                Text(tab.rawValue).tag(tab)
                            }
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 200)
                    }
                }
                .padding()
                
                Divider()
                
                // Response content
                Group {
                    if selectedResponseTab == .body {
                        ScrollView {
                            Group {
                                if let highlighted = highlightedBody {
                                    Text(highlighted)
                                        .font(.system(.body, design: .monospaced))
                                        .textSelection(.enabled)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                } else if !responseBody.isEmpty {
                                    Text(responseBody)
                                        .font(.system(.body, design: .monospaced))
                                        .textSelection(.enabled)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                } else {
                                    Text("No response yet. Send a request to see the results.")
                                        .foregroundColor(.secondary)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                            .padding()
                        }
                        .background(Color(NSColor.textBackgroundColor))
                    } else {
                        // Headers table view
                        if !responseHeaderRows.isEmpty {
                            Table(responseHeaderRows) {
                                TableColumn("Header") { row in
                                    Text(row.key)
                                        .font(.system(.body, design: .monospaced))
                                        .textSelection(.enabled)
                                }
                                .width(min: 200, ideal: 250)
                                
                                TableColumn("Value") { row in
                                    Text(row.value)
                                        .font(.system(.body, design: .monospaced))
                                        .textSelection(.enabled)
                                }
                                .width(min: 400)
                            }
                            .background(Color(NSColor.textBackgroundColor))
                        } else {
                            VStack {
                                Text("No headers to display.")
                                    .foregroundColor(.secondary)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                            .background(Color(NSColor.textBackgroundColor))
                        }
                    }
                }
            }
        }
    }
    
    private func binding(for header: HTTPHeader) -> Binding<HTTPHeader> {
        guard let index = headers.firstIndex(where: { $0.id == header.id }) else {
            return .constant(header)
        }
        return $headers[index]
    }
    
    private func addHeader() {
        headers.append(HTTPHeader(key: "", value: "", enabled: true))
    }
    
    private func removeHeader(_ header: HTTPHeader) {
        headers.removeAll { $0.id == header.id }
    }
    
    private func sendRequest() {
        isLoading = true
        errorMessage = nil
        responseBody = "Sending request..."
        responseHeaderRows = []
        responseStatusLine = ""
        responseTime = ""
        highlightedBody = nil
        
        Task {
            do {
                let httpResponse = try await HTTPClient.shared.makeRequest(
                    url: url,
                    method: selectedMethod,
                    headers: headers
                )
                
                // Process response on background thread
                let (body, responseType, _) = await ResponseFormatter.formatResponseBody(httpResponse)
                
                // Apply syntax highlighting on background thread
                let highlighted = await ResponseFormatter.applySyntaxHighlighting(text: body, type: responseType)
                
                // Update UI on main thread
                await MainActor.run {
                    responseStatusLine = ResponseFormatter.formatStatusLine(httpResponse)
                    responseTime = httpResponse.responseTimeMs
                    
                    // Convert headers to table rows
                    responseHeaderRows = httpResponse.headers
                        .sorted(by: { $0.key < $1.key })
                        .map { ResponseHeaderRow(key: $0.key, value: $0.value) }
                    
                    responseBody = body
                    highlightedBody = highlighted
                    
                    selectedResponseTab = .body
                    isLoading = false
                }
            } catch let error as HTTPClientError {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    responseBody = ""
                    responseHeaderRows = []
                    responseStatusLine = ""
                    responseTime = ""
                    highlightedBody = nil
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Unknown error: \(error.localizedDescription)"
                    responseBody = ""
                    responseHeaderRows = []
                    responseStatusLine = ""
                    responseTime = ""
                    highlightedBody = nil
                    isLoading = false
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .frame(width: 900, height: 700)
}
