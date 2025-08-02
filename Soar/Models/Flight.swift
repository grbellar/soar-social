import Foundation
import SwiftData

@Model
class Flight {
    @Attribute(.unique) var id: UUID
    var departureAirport: Airport
    var arrivalAirport: Airport
    var departureDate: Date
    var arrivalDate: Date
    var aircraftType: String?
    var flightNumber: String?
    var seatClass: SeatClass
    var notes: String?
    
    init(departureAirport: Airport, arrivalAirport: Airport, departureDate: Date, arrivalDate: Date, aircraftType: String? = nil, flightNumber: String? = nil, seatClass: SeatClass, notes: String? = nil) {
        self.id = UUID()
        self.departureAirport = departureAirport
        self.arrivalAirport = arrivalAirport
        self.departureDate = departureDate
        self.arrivalDate = arrivalDate
        self.aircraftType = aircraftType
        self.flightNumber = flightNumber
        self.seatClass = seatClass
        self.notes = notes
    }
    
    var duration: TimeInterval {
        return arrivalDate.timeIntervalSince(departureDate)
    }
    
    var durationFormatted: String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        return "\(hours)h \(minutes)m"
    }
    
    var routeName: String {
        return "\(departureAirport.iataCode) → \(arrivalAirport.iataCode)"
    }
}