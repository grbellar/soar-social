import Foundation
import CoreLocation

struct DistanceCalculator {
    
    static func distanceBetweenAirports(_ airport1: Airport, _ airport2: Airport) -> Double {
        let location1 = CLLocation(latitude: airport1.latitude, longitude: airport1.longitude)
        let location2 = CLLocation(latitude: airport2.latitude, longitude: airport2.longitude)
        
        // Distance in meters, convert to miles
        let distanceInMeters = location1.distance(from: location2)
        let distanceInMiles = distanceInMeters / 1609.344
        
        return distanceInMiles
    }
    
    static func distanceForFlight(_ flight: Flight) -> Double {
        return distanceBetweenAirports(flight.departureAirport, flight.arrivalAirport)
    }
    
    static func formatDistance(_ distance: Double) -> String {
        if distance >= 1000 {
            return String(format: "%.1fK mi", distance / 1000)
        } else {
            return String(format: "%.0f mi", distance)
        }
    }
    
    static func formatDistanceFull(_ distance: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        
        return "\(formatter.string(from: NSNumber(value: distance)) ?? "0") miles"
    }
}