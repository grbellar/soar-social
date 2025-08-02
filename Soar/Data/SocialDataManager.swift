import Foundation
import SwiftData

class SocialDataManager {
    static let shared = SocialDataManager()
    
    private init() {}
    
    func loadSampleSocialData(context: ModelContext) {
        // Check if we already have social posts
        let descriptor = FetchDescriptor<SocialPost>()
        let existingPosts = try? context.fetch(descriptor)
        
        guard existingPosts?.isEmpty ?? true else { return }
        
        // Get some existing flights to create posts for
        let flightDescriptor = FetchDescriptor<Flight>(sortBy: [SortDescriptor(\.departureDate, order: .reverse)])
        guard let flights = try? context.fetch(flightDescriptor), !flights.isEmpty else { return }
        
        // Create sample posts for the first few flights
        let sampleCaptions = [
            "Amazing views from 35,000 feet! ✈️",
            "Business trip made fun with great company 😊",
            "Weekend getaway vibes! Can't wait to explore 🌎",
            "Flying back home after an incredible adventure! 🏡",
            nil // Some posts without captions
        ]
        
        for (index, flight) in flights.prefix(3).enumerated() {
            let caption = index < sampleCaptions.count ? sampleCaptions[index] : nil
            let post = SocialPost(flight: flight, caption: caption)
            context.insert(post)
            
            // Add some sample interactions
            addSampleInteractions(to: post, context: context)
        }
        
        do {
            try context.save()
        } catch {
            print("Error saving sample social data: \(error)")
        }
    }
    
    private func addSampleInteractions(to post: SocialPost, context: ModelContext) {
        let friends = ["friend_1", "friend_2", "friend_3"]
        let comments = [
            "Wow, looks amazing!",
            "Safe travels! ✈️",
            "So jealous! Have fun!",
            "Great shot!",
            "Love this route!"
        ]
        
        // Add some likes
        for friend in friends.prefix(Int.random(in: 1...3)) {
            let like = PostInteraction(post: post, userId: friend, type: .like)
            context.insert(like)
        }
        
        // Add some comments
        for _ in 0..<Int.random(in: 0...2) {
            let friend = friends.randomElement() ?? "friend_1"
            let comment = comments.randomElement() ?? "Nice!"
            let interaction = PostInteraction(post: post, userId: friend, type: .comment, content: comment)
            context.insert(interaction)
        }
    }
}