//
//  GasLoggerApp.swift
//  GasLogger
//
//  Created by Carl on 4/2/25.
//

import SwiftUI
import SwiftData

@main
struct GasLoggerApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
        // add model containers for swift data
        .modelContainer(for: Vehicle.self)
        .modelContainer(for: Maintenance.self)
        .modelContainer(for: FillUp.self)
    }
}
