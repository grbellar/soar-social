import Foundation
import SwiftData

@MainActor
class AchievementManager: ObservableObject {
    static let shared = AchievementManager()
    
    @Published var newlyUnlockedAchievements: [Achievement] = []
    
    private init() {}
    
    func checkAchievements(for flights: [Flight], context: ModelContext) {
        let existingAchievements = fetchAchievements(context: context)
        var newlyUnlocked: [Achievement] = []
        
        for achievementType in AchievementType.allCases {
            let existingAchievement = existingAchievements.first { $0.type == achievementType }
            
            if let achievement = existingAchievement {
                let wasUnlocked = achievement.isUnlocked
                updateAchievementProgress(achievement, with: flights, context: context)
                
                if !wasUnlocked && achievement.isUnlocked {
                    achievement.unlockedDate = Date()
                    newlyUnlocked.append(achievement)
                }
            } else {
                let newAchievement = Achievement(type: achievementType)
                updateAchievementProgress(newAchievement, with: flights, context: context)
                
                if newAchievement.isUnlocked {
                    newAchievement.unlockedDate = Date()
                    newlyUnlocked.append(newAchievement)
                }
                
                context.insert(newAchievement)
            }
        }
        
        try? context.save()
        
        if !newlyUnlocked.isEmpty {
            self.newlyUnlockedAchievements = newlyUnlocked
        }
    }
    
    private func updateAchievementProgress(_ achievement: Achievement, with flights: [Flight], context: ModelContext) {
        let currentValue = calculateCurrentValue(for: achievement.type, flights: flights, context: context)
        achievement.currentValue = currentValue
        achievement.progress = currentValue
        
        if currentValue >= achievement.type.targetValue && !achievement.isUnlocked {
            achievement.isUnlocked = true
            achievement.unlockedDate = Date()
        }
    }
    
    private func calculateCurrentValue(for type: AchievementType, flights: [Flight], context: ModelContext) -> Double {
        switch type {
        // Distance achievements
        case .miles10K, .miles25K, .miles50K, .miles100K, .miles250K, .miles500K, .miles1M:
            return flights.reduce(0) { total, flight in
                total + DistanceCalculator.distanceForFlight(flight)
            }
            
        // Flight count achievements
        case .flights5, .flights10, .flights25, .flights50, .flights100, .flights250, .flights500:
            return Double(flights.count)
            
        // Country achievements
        case .countries5, .countries10, .countries25, .countries50:
            let uniqueCountries = Set(flights.flatMap { [$0.departureAirport.country, $0.arrivalAirport.country] })
            return Double(uniqueCountries.count)
            
        // Special achievements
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
            let uniqueAircraft = Set(flights.map { $0.aircraftType })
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
            
        // Social achievements
        case .socialButterfly:
            let postDescriptor = FetchDescriptor<SocialPost>()
            let posts = (try? context.fetch(postDescriptor)) ?? []
            return Double(posts.count)
            
        case .influencer:
            let postDescriptor = FetchDescriptor<SocialPost>()
            let posts = (try? context.fetch(postDescriptor)) ?? []
            let totalLikes = posts.reduce(0) { sum, post in
                sum + post.likeCount
            }
            return Double(totalLikes)
            
        case .commentator:
            let interactionDescriptor = FetchDescriptor<PostInteraction>()
            let interactions = (try? context.fetch(interactionDescriptor)) ?? []
            let comments = interactions.filter { $0.type == .comment && $0.userId == "current_user" }
            return Double(comments.count)
        }
    }
    
    private func fetchAchievements(context: ModelContext) -> [Achievement] {
        let fetchDescriptor = FetchDescriptor<Achievement>()
        return (try? context.fetch(fetchDescriptor)) ?? []
    }
    
    func clearNewAchievements() {
        newlyUnlockedAchievements.removeAll()
    }
}

extension Airport {
    var continent: String {
        // Simple continent mapping based on country
        switch country {
        case "United States", "Canada", "Mexico":
            return "North America"
        case "United Kingdom", "France", "Germany", "Netherlands", "Spain", "Italy", "Switzerland":
            return "Europe"
        case "Japan", "China", "South Korea", "Singapore", "Thailand", "India":
            return "Asia"
        case "Australia", "New Zealand":
            return "Oceania"
        case "Brazil", "Argentina", "Chile", "Peru", "Colombia":
            return "South America"
        case "Egypt", "South Africa":
            return "Africa"
        default:
            return "Unknown"
        }
    }
    
    var isCapitalCity: Bool {
        let capitals = [
            "London", "Paris", "Berlin", "Madrid", "Rome", "Amsterdam",
            "Tokyo", "Beijing", "Seoul", "New Delhi", "Bangkok", "Singapore",
            "Washington", "Ottawa", "Mexico City",
            "Cairo", "Johannesburg", "Cape Town",
            "Canberra", "Wellington"
        ]
        return capitals.contains(city)
    }
    
    var isIsland: Bool {
        let islandCities = [
            "Tokyo", "Osaka", "Sapporo", // Japan
            "Singapore", // Singapore
            "Auckland", "Christchurch", // New Zealand
            "Honolulu", "Maui", // Hawaii
            "Reykjavik", // Iceland
            "Dublin", // Ireland
            "London" // UK is an island
        ]
        return islandCities.contains(city)
    }
}