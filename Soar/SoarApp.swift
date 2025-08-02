//
//  SoarApp.swift
//  Soar
//
//  Created by Grant Bellar on 7/30/25.
//

import SwiftUI
import SwiftData

@main
struct SoarApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Flight.self,
            Airport.self,
            Achievement.self,
            SocialPost.self,
            PostInteraction.self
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
                .onAppear {
                    // Load sample data when app starts
                    let context = sharedModelContainer.mainContext
                    Task { @MainActor in
                        DataManager.shared.loadSampleData(context: context)
                        SocialDataManager.shared.loadSampleSocialData(context: context)
                    }
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
