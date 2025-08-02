import Foundation

enum SeatClass: String, CaseIterable, Identifiable, Codable {
    case economy = "Economy"
    case premiumEconomy = "Premium Economy"
    case business = "Business"
    case first = "First"
    
    var id: String { self.rawValue }
    
    var displayName: String {
        return self.rawValue
    }
}