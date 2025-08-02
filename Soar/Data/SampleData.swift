import Foundation

struct SampleData {
    static let airports = [
        Airport(iataCode: "JFK", icaoCode: "KJFK", name: "John F. Kennedy International Airport", city: "New York", country: "United States", latitude: 40.6413, longitude: -73.7781),
        Airport(iataCode: "LAX", icaoCode: "KLAX", name: "Los Angeles International Airport", city: "Los Angeles", country: "United States", latitude: 33.9425, longitude: -118.4081),
        Airport(iataCode: "LHR", icaoCode: "EGLL", name: "London Heathrow Airport", city: "London", country: "United Kingdom", latitude: 51.4700, longitude: -0.4543),
        Airport(iataCode: "NRT", icaoCode: "RJAA", name: "Narita International Airport", city: "Tokyo", country: "Japan", latitude: 35.7720, longitude: 140.3929),
        Airport(iataCode: "CDG", icaoCode: "LFPG", name: "Charles de Gaulle Airport", city: "Paris", country: "France", latitude: 49.0097, longitude: 2.5479)
    ]
    
    static let flights = [
        Flight(
            departureAirport: airports[0], // JFK
            arrivalAirport: airports[2],   // LHR
            departureDate: Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date(),
            arrivalDate: Calendar.current.date(byAdding: .day, value: -29, to: Date()) ?? Date(),
            aircraftType: "Boeing 777-300ER",
            flightNumber: "BA178",
            seatClass: .business,
            notes: "Great flight with excellent service"
        ),
        Flight(
            departureAirport: airports[2], // LHR
            arrivalAirport: airports[4],   // CDG
            departureDate: Calendar.current.date(byAdding: .day, value: -25, to: Date()) ?? Date(),
            arrivalDate: Calendar.current.date(byAdding: .day, value: -25, to: Date()) ?? Date(),
            aircraftType: "Airbus A320",
            flightNumber: "AF1234",
            seatClass: .economy,
            notes: nil
        ),
        Flight(
            departureAirport: airports[1], // LAX
            arrivalAirport: airports[3],   // NRT
            departureDate: Calendar.current.date(byAdding: .day, value: -10, to: Date()) ?? Date(),
            arrivalDate: Calendar.current.date(byAdding: .day, value: -9, to: Date()) ?? Date(),
            aircraftType: "Boeing 787-9",
            flightNumber: "JL061",
            seatClass: .premiumEconomy,
            notes: "Long flight but comfortable"
        )
    ]
}