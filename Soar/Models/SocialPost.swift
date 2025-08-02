import Foundation
import SwiftData

@Model
class SocialPost {
    @Attribute(.unique) var id: UUID
    var flight: Flight
    var caption: String?
    var createdAt: Date
    var isPublic: Bool
    
    @Relationship(deleteRule: .cascade, inverse: \PostInteraction.post)
    var interactions: [PostInteraction] = []
    
    init(flight: Flight, caption: String? = nil, isPublic: Bool = true) {
        self.id = UUID()
        self.flight = flight
        self.caption = caption
        self.createdAt = Date()
        self.isPublic = isPublic
    }
    
    var likeCount: Int {
        interactions.filter { $0.type == .like }.count
    }
    
    var commentCount: Int {
        interactions.filter { $0.type == .comment }.count
    }
    
    var isLikedByCurrentUser: Bool {
        interactions.contains { $0.type == .like && $0.userId == "current_user" }
    }
}