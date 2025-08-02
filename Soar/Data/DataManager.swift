import Foundation
import SwiftData

@MainActor
class DataManager: ObservableObject {
    static let shared = DataManager()
    
    private init() {}
    
    func loadSampleData(context: ModelContext) {
        // Simple sample airports for MVP
        let sampleAirports = [
            ("JFK", "KJFK", "John F. Kennedy International Airport", "New York", "United States", 40.6413, -73.7781),
            ("LAX", "KLAX", "Los Angeles International Airport", "Los Angeles", "United States", 33.9425, -118.4081),
            ("LHR", "EGLL", "London Heathrow Airport", "London", "United Kingdom", 51.4700, -0.4543),
            ("CDG", "LFPG", "Charles de Gaulle Airport", "Paris", "France", 49.0097, 2.5479),
            ("NRT", "RJAA", "Narita International Airport", "Tokyo", "Japan", 35.7720, 140.3929),
            ("PHX", "KPHX", "Phoenix Sky Harbor International Airport", "Phoenix", "United States", 33.4484, -112.0740),
            ("DEN", "KDEN", "Denver International Airport", "Denver", "United States", 39.8561, -104.6737),
            ("SFO", "KSFO", "San Francisco International Airport", "San Francisco", "United States", 37.6213, -122.3790),
            ("ORD", "KORD", "O'Hare International Airport", "Chicago", "United States", 41.9742, -87.9073),
            ("ATL", "KATL", "Hartsfield-Jackson Atlanta International Airport", "Atlanta", "United States", 33.6407, -84.4277)
        ]
        
        // Create airports
        for data in sampleAirports {
            let airport = Airport(
                iataCode: data.0,
                icaoCode: data.1,
                name: data.2,
                city: data.3,
                country: data.4,
                latitude: data.5,
                longitude: data.6
            )
            context.insert(airport)
        }
        
        try? context.save()
        print("Loaded \(sampleAirports.count) sample airports")
        
        createSampleFlights(context: context)
    }
    
    private func createSampleFlights(context: ModelContext) {
        let fetchDescriptor = FetchDescriptor<Airport>()
        let airports = (try? context.fetch(fetchDescriptor)) ?? []
        
        guard !airports.isEmpty else { return }
        
        let calendar = Calendar.current
        
        // Find airports for sample flights
        let jfk = airports.first { $0.iataCode == "JFK" }
        let lax = airports.first { $0.iataCode == "LAX" }
        let lhr = airports.first { $0.iataCode == "LHR" }
        let cdg = airports.first { $0.iataCode == "CDG" }
        let nrt = airports.first { $0.iataCode == "NRT" }
        let phx = airports.first { $0.iataCode == "PHX" }
        let sfo = airports.first { $0.iataCode == "SFO" }
        
        var sampleFlights: [Flight] = []
        
        // JFK to LHR (Transatlantic)
        if let jfk = jfk, let lhr = lhr {
            let flight1 = Flight(
                departureAirport: jfk,
                arrivalAirport: lhr,
                departureDate: calendar.date(byAdding: .day, value: -30, to: Date()) ?? Date(),
                arrivalDate: calendar.date(byAdding: .day, value: -29, to: Date()) ?? Date(),
                aircraftType: "Boeing 777-300ER",
                flightNumber: "BA178",
                seatClass: .business,
                notes: "Amazing transatlantic flight with great views"
            )
            sampleFlights.append(flight1)
        }
        
        // LAX to NRT (Transpacific)
        if let lax = lax, let nrt = nrt {
            let flight2 = Flight(
                departureAirport: lax,
                arrivalAirport: nrt,
                departureDate: calendar.date(byAdding: .day, value: -20, to: Date()) ?? Date(),
                arrivalDate: calendar.date(byAdding: .day, value: -19, to: Date()) ?? Date(),
                aircraftType: "Boeing 787-9",
                flightNumber: "JL061",
                seatClass: .premiumEconomy,
                notes: "Long Pacific crossing with beautiful sunrise"
            )
            sampleFlights.append(flight2)
        }
        
        // PHX to SFO (Domestic)
        if let phx = phx, let sfo = sfo {
            let flight3 = Flight(
                departureAirport: phx,
                arrivalAirport: sfo,
                departureDate: calendar.date(byAdding: .day, value: -10, to: Date()) ?? Date(),
                arrivalDate: calendar.date(byAdding: .day, value: -10, to: Date()) ?? Date(),
                aircraftType: "Airbus A320",
                flightNumber: "WN1234",
                seatClass: .economy,
                notes: "Quick domestic hop"
            )
            sampleFlights.append(flight3)
        }
        
        // LHR to CDG (Short European)
        if let lhr = lhr, let cdg = cdg {
            let flight4 = Flight(
                departureAirport: lhr,
                arrivalAirport: cdg,
                departureDate: calendar.date(byAdding: .day, value: -5, to: Date()) ?? Date(),
                arrivalDate: calendar.date(byAdding: .day, value: -5, to: Date()) ?? Date(),
                aircraftType: "Airbus A319",
                flightNumber: "AF1234",
                seatClass: .economy,
                notes: "Short European connection"
            )
            sampleFlights.append(flight4)
        }
        
        // Insert sample flights
        for flight in sampleFlights {
            context.insert(flight)
        }
        
        try? context.save()
        print("Created \(sampleFlights.count) sample flights")
    }
}