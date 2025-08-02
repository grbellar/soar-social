import SwiftUI
import SwiftData

struct AchievementGalleryView: View {
    @Query private var achievements: [Achievement]
    @Query private var flights: [Flight]
    @Environment(\.modelContext) private var modelContext
    @StateObject private var achievementManager = AchievementManager.shared
    @State private var selectedCategory: AchievementCategory = .distance
    
    var filteredAchievements: [Achievement] {
        achievements.filter { $0.type.category == selectedCategory }
    }
    
    var achievementsByType: [AchievementType: Achievement] {
        Dictionary(uniqueKeysWithValues: achievements.map { ($0.type, $0) })
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Category Picker
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(AchievementCategory.allCases, id: \.self) { category in
                            CategoryChip(
                                category: category,
                                isSelected: selectedCategory == category
                            ) {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 12)
                
                // Achievements Grid
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        ForEach(AchievementType.allCases.filter { $0.category == selectedCategory }, id: \.self) { type in
                            let achievement = achievementsByType[type]
                            AchievementCard(
                                achievementType: type,
                                achievement: achievement,
                                flights: flights
                            )
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle("Achievements")
            .onAppear {
                achievementManager.checkAchievements(for: flights, context: modelContext)
            }
        }
    }
}

struct CategoryChip: View {
    let category: AchievementCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category.iconName)
                    .font(.caption)
                Text(category.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.blue : Color.gray.opacity(0.2))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(16)
        }
    }
}

struct AchievementCard: View {
    let achievementType: AchievementType
    let achievement: Achievement?
    let flights: [Flight]
    
    private var currentProgress: Double {
        guard let achievement = achievement else {
            return StatisticsCalculator.shared.calculateCurrentValue(for: achievementType, flights: flights)
        }
        return achievement.currentValue
    }
    
    private var isUnlocked: Bool {
        achievement?.isUnlocked ?? false
    }
    
    private var progressPercentage: Double {
        min(currentProgress / achievementType.targetValue, 1.0)
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Icon and Status
            ZStack {
                Circle()
                    .fill(isUnlocked ? .blue : Color.gray.opacity(0.3))
                    .frame(width: 60, height: 60)
                
                Image(systemName: achievementType.iconName)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(isUnlocked ? .white : .gray)
                
                if isUnlocked {
                    Circle()
                        .stroke(Color.yellow, lineWidth: 3)
                        .frame(width: 66, height: 66)
                }
            }
            
            // Title and Description
            VStack(spacing: 4) {
                Text(achievementType.title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(isUnlocked ? .primary : .secondary)
                
                Text(achievementType.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            
            // Progress
            if !isUnlocked {
                VStack(spacing: 6) {
                    ProgressView(value: progressPercentage)
                        .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                    
                    HStack {
                        Text("\(Int(currentProgress))")
                            .font(.caption2)
                            .fontWeight(.medium)
                        Spacer()
                        Text("\(Int(achievementType.targetValue))")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            } else if let unlockedDate = achievement?.unlockedDate {
                Text("Unlocked \(unlockedDate, style: .date)")
                    .font(.caption2)
                    .foregroundColor(.blue)
                    .fontWeight(.medium)
            }
        }
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isUnlocked ? Color.blue.opacity(0.3) : Color.clear, lineWidth: 1)
        )
        .scaleEffect(isUnlocked ? 1.0 : 0.95)
        .animation(.spring(response: 0.3), value: isUnlocked)
    }
}

extension StatisticsCalculator {
    func calculateCurrentValue(for type: AchievementType, flights: [Flight]) -> Double {
        switch type {
        case .miles10K, .miles25K, .miles50K, .miles100K, .miles250K, .miles500K, .miles1M:
            return flights.reduce(0) { total, flight in
                total + DistanceCalculator.distanceForFlight(flight)
            }
            
        case .flights5, .flights10, .flights25, .flights50, .flights100, .flights250, .flights500:
            return Double(flights.count)
            
        case .countries5, .countries10, .countries25, .countries50:
            let uniqueCountries = Set(flights.flatMap { [$0.departureAirport.country, $0.arrivalAirport.country] })
            return Double(uniqueCountries.count)
            
        case .continentExplorer:
            let continents = Set(flights.flatMap { [$0.departureAirport.continent, $0.arrivalAirport.continent] })
            return Double(continents.count)
            
        case .longHaulLegend:
            let longHaulFlights = flights.filter { DistanceCalculator.distanceForFlight($0) > 8000 }
            return longHaulFlights.isEmpty ? 0 : 1
            
        case .shortHopSpecialist:
            let shortFlights = flights.filter { DistanceCalculator.distanceForFlight($0) < 500 }
            return Double(shortFlights.count)
            
        case .aircraftCollector:
            let uniqueAircraft = Set(flights.compactMap { $0.aircraftType })
            return Double(uniqueAircraft.count)
            
        case .businessTraveler:
            let businessFlights = flights.filter { $0.seatClass == .business }
            return Double(businessFlights.count)
            
        case .budgetExplorer:
            let economyFlights = flights.filter { $0.seatClass == .economy }
            return Double(economyFlights.count)
            
        case .capitalCities:
            let capitalCities = flights.flatMap { [$0.departureAirport, $0.arrivalAirport] }
                .filter { $0.isCapitalCity }
            let uniqueCapitals = Set(capitalCities.map { $0.city })
            return Double(uniqueCapitals.count)
            
        case .islandHopper:
            let islandAirports = flights.flatMap { [$0.departureAirport, $0.arrivalAirport] }
                .filter { $0.isIsland }
            let uniqueIslands = Set(islandAirports.map { $0.city })
            return Double(uniqueIslands.count)
            
        // Social achievements - require database access, return 0 for UI display
        case .socialButterfly, .influencer, .commentator:
            return 0
        }
    }
}

#Preview {
    AchievementGalleryView()
}