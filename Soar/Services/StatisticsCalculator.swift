import Foundation
import SwiftUI

struct TravelStatistics {
    // Basic Stats
    var totalMiles: Double
    var totalFlights: Int
    var uniqueCountries: Int
    var uniqueContinents: Int
    var totalHoursFlown: Double
    
    // Geographic Analysis
    var continentBreakdown: [String: Int]
    var topCountries: [(country: String, flights: Int)]
    var topAirports: [(airport: String, flights: Int)]
    var averageDistanceFromHome: Double
    
    // Flight Analysis
    var classDistribution: [SeatClass: Int]
    var aircraftTypes: [String: Int]
    var airlines: [String: Int]
    var routeAnalysis: [String: Int]
    
    // Time Analysis
    var monthlyPattern: [Int: Int] // Month -> Flight count
    var yearlyTrends: [Int: Double] // Year -> Miles
    var averageFlightDistance: Double
    var longestFlight: Double
    var shortestFlight: Double
    
    // Records
    var busiestMonth: String
    var longestRoute: String
    var mostVisitedCountry: String
    var favoriteAircraft: String
}

@MainActor
class StatisticsCalculator: ObservableObject {
    static let shared = StatisticsCalculator()
    
    private init() {}
    
    func calculateStatistics(for flights: [Flight]) -> TravelStatistics {
        guard !flights.isEmpty else {
            return TravelStatistics(
                totalMiles: 0, totalFlights: 0, uniqueCountries: 0, uniqueContinents: 0,
                totalHoursFlown: 0, continentBreakdown: [:], topCountries: [],
                topAirports: [], averageDistanceFromHome: 0, classDistribution: [:],
                aircraftTypes: [:], airlines: [:], routeAnalysis: [:], monthlyPattern: [:],
                yearlyTrends: [:], averageFlightDistance: 0, longestFlight: 0,
                shortestFlight: 0, busiestMonth: "", longestRoute: "",
                mostVisitedCountry: "", favoriteAircraft: ""
            )
        }
        
        // Basic calculations
        let totalMiles = flights.reduce(0) { $0 + DistanceCalculator.distanceForFlight($1) }
        let totalFlights = flights.count
        
        // Geographic analysis
        let allCountries = flights.flatMap { [$0.departureAirport.country, $0.arrivalAirport.country] }
        let uniqueCountries = Set(allCountries).count
        
        let allContinents = flights.flatMap { [$0.departureAirport.continent, $0.arrivalAirport.continent] }
        let uniqueContinents = Set(allContinents).count
        
        let continentBreakdown = Dictionary(grouping: allContinents, by: { $0 })
            .mapValues { $0.count }
        
        // Country analysis
        let countryFlights = Dictionary(grouping: flights) { flight in
            [flight.departureAirport.country, flight.arrivalAirport.country]
        }
        
        var countryVisits: [String: Int] = [:]
        for flight in flights {
            countryVisits[flight.departureAirport.country, default: 0] += 1
            countryVisits[flight.arrivalAirport.country, default: 0] += 1
        }
        
        let topCountries = countryVisits.sorted { $0.value > $1.value }
            .prefix(5)
            .map { (country: $0.key, flights: $0.value) }
        
        // Airport analysis
        var airportVisits: [String: Int] = [:]
        for flight in flights {
            airportVisits[flight.departureAirport.iataCode, default: 0] += 1
            airportVisits[flight.arrivalAirport.iataCode, default: 0] += 1
        }
        
        let topAirports = airportVisits.sorted { $0.value > $1.value }
            .prefix(5)
            .map { (airport: $0.key, flights: $0.value) }
        
        // Class distribution
        let classDistribution = Dictionary(grouping: flights, by: { $0.seatClass })
            .mapValues { $0.count }
        
        // Aircraft analysis
        let flightsWithAircraft = flights.compactMap { $0.aircraftType }
        let aircraftTypes = Dictionary(grouping: flightsWithAircraft, by: { $0 })
            .mapValues { $0.count }
        
        // Airline analysis (extracted from flight numbers)
        var airlines: [String: Int] = [:]
        for flight in flights {
            if let flightNumber = flight.flightNumber,
               let airline = extractAirline(from: flightNumber) {
                airlines[airline, default: 0] += 1
            }
        }
        
        // Route analysis
        let routeAnalysis = Dictionary(grouping: flights, by: { flight in
            "\(flight.departureAirport.iataCode)-\(flight.arrivalAirport.iataCode)"
        }).mapValues { $0.count }
        
        // Time analysis
        let calendar = Calendar.current
        let monthlyPattern = Dictionary(grouping: flights, by: { flight in
            calendar.component(.month, from: flight.departureDate)
        }).mapValues { $0.count }
        
        let yearlyTrends = Dictionary(grouping: flights, by: { flight in
            calendar.component(.year, from: flight.departureDate)
        }).mapValues { flights in
            flights.reduce(0) { $0 + DistanceCalculator.distanceForFlight($1) }
        }
        
        // Distance calculations
        let distances = flights.map { DistanceCalculator.distanceForFlight($0) }
        let averageFlightDistance = totalMiles / Double(totalFlights)
        let longestFlight = distances.max() ?? 0
        let shortestFlight = distances.min() ?? 0
        
        // Flight duration estimation (assuming average speed of 500 mph)
        let totalHoursFlown = totalMiles / 500
        
        // Home airport estimation (most frequent departure airport)
        let departureAirports = flights.map { $0.departureAirport.iataCode }
        let homeAirport = Dictionary(grouping: departureAirports, by: { $0 })
            .max { $0.value.count < $1.value.count }?.key
        
        let averageDistanceFromHome = calculateAverageDistanceFromHome(flights: flights, homeAirport: homeAirport)
        
        // Records
        let busiestMonth = monthlyPattern.max { $0.value < $1.value }?.key
        let busiestMonthName = busiestMonth != nil ? calendar.monthSymbols[busiestMonth! - 1] : ""
        
        let longestRoute = routeAnalysis.max { 
            DistanceCalculator.distanceForRoute($0.key) < DistanceCalculator.distanceForRoute($1.key) 
        }?.key ?? ""
        
        let mostVisitedCountry = topCountries.first?.country ?? ""
        let favoriteAircraft = aircraftTypes.max { $0.value < $1.value }?.key ?? "Unknown"
        
        return TravelStatistics(
            totalMiles: totalMiles,
            totalFlights: totalFlights,
            uniqueCountries: uniqueCountries,
            uniqueContinents: uniqueContinents,
            totalHoursFlown: totalHoursFlown,
            continentBreakdown: continentBreakdown,
            topCountries: topCountries,
            topAirports: topAirports,
            averageDistanceFromHome: averageDistanceFromHome,
            classDistribution: classDistribution,
            aircraftTypes: aircraftTypes,
            airlines: airlines,
            routeAnalysis: routeAnalysis,
            monthlyPattern: monthlyPattern,
            yearlyTrends: yearlyTrends,
            averageFlightDistance: averageFlightDistance,
            longestFlight: longestFlight,
            shortestFlight: shortestFlight,
            busiestMonth: busiestMonthName,
            longestRoute: longestRoute,
            mostVisitedCountry: mostVisitedCountry,
            favoriteAircraft: favoriteAircraft
        )
    }
    
    private func extractAirline(from flightNumber: String) -> String? {
        // Extract airline code from flight number (e.g., "BA178" -> "BA")
        let airlineCodes = ["BA", "AA", "UA", "DL", "WN", "JL", "AF", "LH", "KL", "VS", "EK", "QF", "CX", "SQ"]
        
        for code in airlineCodes {
            if flightNumber.hasPrefix(code) {
                return code
            }
        }
        
        // Fallback: take first 2 characters if they're letters
        let prefix = String(flightNumber.prefix(2))
        if prefix.allSatisfy({ $0.isLetter }) {
            return prefix
        }
        
        return nil
    }
    
    private func calculateAverageDistanceFromHome(flights: [Flight], homeAirport: String?) -> Double {
        guard let home = homeAirport else { return 0 }
        
        let homeFlights = flights.filter { $0.departureAirport.iataCode == home }
        guard !homeFlights.isEmpty else { return 0 }
        
        let totalDistance = homeFlights.reduce(0) { total, flight in
            total + DistanceCalculator.distanceForFlight(flight)
        }
        
        return totalDistance / Double(homeFlights.count)
    }
}

extension DistanceCalculator {
    static func distanceForRoute(_ route: String) -> Double {
        // This is a simplified calculation for route comparison
        // In a real app, you'd look up the actual airports and calculate distance
        return Double(route.count * 100) // Placeholder
    }
}