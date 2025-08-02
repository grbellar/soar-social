//
//  ContentView.swift
//  Soar
//
//  Created by Grant Bellar on 7/30/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var flights: [Flight]
    @StateObject private var achievementManager = AchievementManager.shared
    
    var body: some View {
        TabView {
            FlightsView()
                .tabItem {
                    Image(systemName: "airplane")
                    Text("Flights")
                }
            
            MapView()
                .tabItem {
                    Image(systemName: "map.fill")
                    Text("Map")
                }
            
            SocialFeedView()
                .tabItem {
                    Image(systemName: "person.2.fill")
                    Text("Feed")
                }
            
            StatsView()
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text("Stats")
                }
            
            AddFlightView()
                .tabItem {
                    Image(systemName: "plus.circle.fill")
                    Text("Add Flight")
                }
        }
        .tint(.blue)
        .achievementNotifications()
        .onChange(of: flights.count) { _ in
            achievementManager.checkAchievements(for: flights, context: modelContext)
        }
        .onAppear {
            achievementManager.checkAchievements(for: flights, context: modelContext)
        }
    }
}

#Preview {
    ContentView()
}
