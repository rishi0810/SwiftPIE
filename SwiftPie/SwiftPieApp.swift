//
//  SwiftPieApp.swift
//  SwiftPie
//
//  Created by Rishi Raj on 11/12/25.
//

import SwiftUI

@main
struct SwiftPieApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 800, minHeight: 600)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
    }
}
