import Foundation
import SwiftData

enum InteractionType: String, Codable, CaseIterable {
    case like = "like"
    case comment = "comment"
}

@Model
class PostInteraction {
    @Attribute(.unique) var id: UUID
    var post: SocialPost?
    var userId: String
    var type: InteractionType
    var content: String?
    var createdAt: Date
    
    init(post: SocialPost, userId: String, type: InteractionType, content: String? = nil) {
        self.id = UUID()
        self.post = post
        self.userId = userId
        self.type = type
        self.content = content
        self.createdAt = Date()
    }
    
    var displayName: String {
        switch userId {
        case "current_user":
            return "You"
        case "friend_1":
            return "Alex"
        case "friend_2":
            return "Sarah"
        case "friend_3":
            return "Mike"
        default:
            return "User"
        }
    }
}