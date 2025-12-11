//
//  SwiftPieApp.swift
//  SwiftPie
//
//  Created by Rishi Raj on 11/12/25.
//

import SwiftUI
import CoreData

@main
struct SwiftPieApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
