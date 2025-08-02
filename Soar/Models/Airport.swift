import Foundation
import SwiftData

@Model
class Airport {
    @Attribute(.unique) var id: UUID
    var iataCode: String
    var icaoCode: String
    var name: String
    var city: String
    var country: String
    var latitude: Double
    var longitude: Double
    
    init(iataCode: String, icaoCode: String, name: String, city: String, country: String, latitude: Double, longitude: Double) {
        self.id = UUID()
        self.iataCode = iataCode
        self.icaoCode = icaoCode
        self.name = name
        self.city = city
        self.country = country
        self.latitude = latitude
        self.longitude = longitude
    }
    
    var displayName: String {
        return "\(iataCode) - \(name)"
    }
    
    var cityCountry: String {
        return "\(city), \(country)"
    }
}