import Foundation
import SwiftData

@Model
class Achievement {
    @Attribute(.unique) var id: UUID
    var type: AchievementType
    var isUnlocked: Bool
    var progress: Double
    var unlockedDate: Date?
    var currentValue: Double
    
    init(type: AchievementType) {
        self.id = UUID()
        self.type = type
        self.isUnlocked = false
        self.progress = 0.0
        self.unlockedDate = nil
        self.currentValue = 0.0
    }
    
    var progressPercentage: Double {
        min(progress / type.targetValue, 1.0) * 100
    }
    
    var isCompleted: Bool {
        progress >= type.targetValue
    }
}

enum AchievementType: String, CaseIterable, Codable {
    // Distance Milestones
    case miles10K = "miles_10k"
    case miles25K = "miles_25k"
    case miles50K = "miles_50k"
    case miles100K = "miles_100k"
    case miles250K = "miles_250k"
    case miles500K = "miles_500k"
    case miles1M = "miles_1m"
    
    // Flight Count
    case flights5 = "flights_5"
    case flights10 = "flights_10"
    case flights25 = "flights_25"
    case flights50 = "flights_50"
    case flights100 = "flights_100"
    case flights250 = "flights_250"
    case flights500 = "flights_500"
    
    // Country Collection
    case countries5 = "countries_5"
    case countries10 = "countries_10"
    case countries25 = "countries_25"
    case countries50 = "countries_50"
    
    // Special Achievements
    case continentExplorer = "continent_explorer"
    case longHaulLegend = "long_haul_legend"
    case shortHopSpecialist = "short_hop_specialist"
    case aircraftCollector = "aircraft_collector"
    case businessTraveler = "business_traveler"
    case budgetExplorer = "budget_explorer"
    case capitalCities = "capital_cities"
    case islandHopper = "island_hopper"
    
    // Social Achievements
    case socialButterfly = "social_butterfly"
    case influencer = "influencer"
    case commentator = "commentator"
    
    var title: String {
        switch self {
        case .miles10K: return "First Steps"
        case .miles25K: return "Getting Started"
        case .miles50K: return "Frequent Flyer"
        case .miles100K: return "Sky Walker"
        case .miles250K: return "Jet Setter"
        case .miles500K: return "Globe Trotter"
        case .miles1M: return "Million Mile Club"
        
        case .flights5: return "Taking Off"
        case .flights10: return "Aviator"
        case .flights25: return "Sky Veteran"
        case .flights50: return "Frequent Flyer"
        case .flights100: return "Century Club"
        case .flights250: return "Flight Master"
        case .flights500: return "Sky Legend"
        
        case .countries5: return "Explorer"
        case .countries10: return "World Traveler"
        case .countries25: return "Global Nomad"
        case .countries50: return "Country Collector"
        
        case .continentExplorer: return "Continent Explorer"
        case .longHaulLegend: return "Long Haul Legend"
        case .shortHopSpecialist: return "Short Hop Specialist"
        case .aircraftCollector: return "Aircraft Collector"
        case .businessTraveler: return "Business Class"
        case .budgetExplorer: return "Budget Explorer"
        case .capitalCities: return "Capital Cities"
        case .islandHopper: return "Island Hopper"
        
        case .socialButterfly: return "Social Butterfly"
        case .influencer: return "Influencer"
        case .commentator: return "Commentator"
        }
    }
    
    var description: String {
        switch self {
        case .miles10K: return "Fly 10,000 miles"
        case .miles25K: return "Fly 25,000 miles"
        case .miles50K: return "Fly 50,000 miles"
        case .miles100K: return "Fly 100,000 miles"
        case .miles250K: return "Fly 250,000 miles"
        case .miles500K: return "Fly 500,000 miles"
        case .miles1M: return "Fly 1,000,000 miles"
        
        case .flights5: return "Complete 5 flights"
        case .flights10: return "Complete 10 flights"
        case .flights25: return "Complete 25 flights"
        case .flights50: return "Complete 50 flights"
        case .flights100: return "Complete 100 flights"
        case .flights250: return "Complete 250 flights"
        case .flights500: return "Complete 500 flights"
        
        case .countries5: return "Visit 5 countries"
        case .countries10: return "Visit 10 countries"
        case .countries25: return "Visit 25 countries"
        case .countries50: return "Visit 50 countries"
        
        case .continentExplorer: return "Visit all 7 continents"
        case .longHaulLegend: return "Complete a flight over 8,000 miles"
        case .shortHopSpecialist: return "Complete 10 flights under 500 miles"
        case .aircraftCollector: return "Fly on 10 different aircraft types"
        case .businessTraveler: return "Take 20 business class flights"
        case .budgetExplorer: return "Take 50 economy flights"
        case .capitalCities: return "Visit 10 capital cities"
        case .islandHopper: return "Visit 5 island destinations"
        
        case .socialButterfly: return "Share your first flight"
        case .influencer: return "Get 50 likes on your posts"
        case .commentator: return "Write 25 comments"
        }
    }
    
    var iconName: String {
        switch self {
        case .miles10K, .miles25K, .miles50K, .miles100K, .miles250K, .miles500K, .miles1M:
            return "airplane"
        case .flights5, .flights10, .flights25, .flights50, .flights100, .flights250, .flights500:
            return "list.number"
        case .countries5, .countries10, .countries25, .countries50:
            return "globe"
        case .continentExplorer:
            return "globe.americas"
        case .longHaulLegend:
            return "airplane.departure"
        case .shortHopSpecialist:
            return "airplane.arrival"
        case .aircraftCollector:
            return "airplane.circle"
        case .businessTraveler:
            return "crown"
        case .budgetExplorer:
            return "dollarsign.circle"
        case .capitalCities:
            return "building.2"
        case .islandHopper:
            return "water.waves"
        case .socialButterfly:
            return "person.2.fill"
        case .influencer:
            return "heart.fill"
        case .commentator:
            return "message.fill"
        }
    }
    
    var targetValue: Double {
        switch self {
        case .miles10K: return 10000
        case .miles25K: return 25000
        case .miles50K: return 50000
        case .miles100K: return 100000
        case .miles250K: return 250000
        case .miles500K: return 500000
        case .miles1M: return 1000000
        
        case .flights5: return 5
        case .flights10: return 10
        case .flights25: return 25
        case .flights50: return 50
        case .flights100: return 100
        case .flights250: return 250
        case .flights500: return 500
        
        case .countries5: return 5
        case .countries10: return 10
        case .countries25: return 25
        case .countries50: return 50
        
        case .continentExplorer: return 7
        case .longHaulLegend: return 1
        case .shortHopSpecialist: return 10
        case .aircraftCollector: return 10
        case .businessTraveler: return 20
        case .budgetExplorer: return 50
        case .capitalCities: return 10
        case .islandHopper: return 5
        
        case .socialButterfly: return 1
        case .influencer: return 50
        case .commentator: return 25
        }
    }
    
    var category: AchievementCategory {
        switch self {
        case .miles10K, .miles25K, .miles50K, .miles100K, .miles250K, .miles500K, .miles1M:
            return .distance
        case .flights5, .flights10, .flights25, .flights50, .flights100, .flights250, .flights500:
            return .flights
        case .countries5, .countries10, .countries25, .countries50:
            return .geography
        case .continentExplorer, .longHaulLegend, .shortHopSpecialist, .capitalCities, .islandHopper:
            return .exploration
        case .aircraftCollector, .businessTraveler, .budgetExplorer:
            return .experience
        case .socialButterfly, .influencer, .commentator:
            return .social
        }
    }
}

enum AchievementCategory: String, CaseIterable {
    case distance = "Distance"
    case flights = "Flights"
    case geography = "Geography"
    case exploration = "Exploration"
    case experience = "Experience"
    case social = "Social"
    
    var iconName: String {
        switch self {
        case .distance: return "ruler"
        case .flights: return "airplane"
        case .geography: return "globe"
        case .exploration: return "safari"
        case .experience: return "star"
        case .social: return "person.2"
        }
    }
}