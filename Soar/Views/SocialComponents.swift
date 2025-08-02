import SwiftUI
import SwiftData

struct InteractionBar: View {
    let post: SocialPost
    @Binding var showingComments: Bool
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        HStack(spacing: 24) {
            // Like Button
            Button(action: toggleLike) {
                HStack(spacing: 4) {
                    Image(systemName: post.isLikedByCurrentUser ? "heart.fill" : "heart")
                        .foregroundColor(post.isLikedByCurrentUser ? .red : .gray)
                    Text("\(post.likeCount)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Comment Button
            Button(action: { showingComments = true }) {
                HStack(spacing: 4) {
                    Image(systemName: "message")
                        .foregroundColor(.gray)
                    Text("\(post.commentCount)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Share Button (placeholder)
            Button(action: {}) {
                Image(systemName: "square.and.arrow.up")
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    private func toggleLike() {
        if let existingLike = post.interactions.first(where: { $0.type == .like && $0.userId == "current_user" }) {
            modelContext.delete(existingLike)
        } else {
            let like = PostInteraction(post: post, userId: "current_user", type: .like)
            modelContext.insert(like)
        }
        
        do {
            try modelContext.save()
        } catch {
            print("Error saving like: \(error)")
        }
    }
}

struct CommentsPreview: View {
    let post: SocialPost
    @Binding var showingComments: Bool
    
    private var recentComments: [PostInteraction] {
        post.interactions
            .filter { $0.type == .comment }
            .sorted { $0.createdAt > $1.createdAt }
            .prefix(2)
            .map { $0 }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(recentComments, id: \.id) { comment in
                HStack {
                    Text(comment.displayName)
                        .font(.caption)
                        .fontWeight(.semibold)
                    Text(comment.content ?? "")
                        .font(.caption)
                    Spacer()
                }
            }
            
            if post.commentCount > 2 {
                Button("View all \(post.commentCount) comments") {
                    showingComments = true
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
    }
}

struct CommentsSheet: View {
    let post: SocialPost
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var newComment = ""
    
    private var comments: [PostInteraction] {
        post.interactions
            .filter { $0.type == .comment }
            .sorted { $0.createdAt < $1.createdAt }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Comments List
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        ForEach(comments, id: \.id) { comment in
                            CommentRow(comment: comment)
                        }
                    }
                    .padding()
                }
                
                // Comment Input
                HStack {
                    TextField("Add a comment...", text: $newComment)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    Button("Post") {
                        addComment()
                    }
                    .disabled(newComment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding()
            }
            .navigationTitle("Comments")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func addComment() {
        let trimmedComment = newComment.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedComment.isEmpty else { return }
        
        let comment = PostInteraction(post: post, userId: "current_user", type: .comment, content: trimmedComment)
        modelContext.insert(comment)
        
        do {
            try modelContext.save()
            newComment = ""
        } catch {
            print("Error saving comment: \(error)")
        }
    }
}

struct CommentRow: View {
    let comment: PostInteraction
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(.blue)
                .frame(width: 32, height: 32)
                .overlay(
                    Text(String(comment.displayName.prefix(1)))
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(comment.displayName)
                        .font(.caption)
                        .fontWeight(.semibold)
                    
                    Text(comment.createdAt, style: .relative)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Text(comment.content ?? "")
                    .font(.subheadline)
            }
            
            Spacer()
        }
    }
}

#Preview {
    let flight = Flight(
        departureAirport: Airport(iataCode: "LAX", icaoCode: "KLAX", name: "Los Angeles International", city: "Los Angeles", country: "United States", latitude: 33.9425, longitude: -118.4081),
        arrivalAirport: Airport(iataCode: "JFK", icaoCode: "KJFK", name: "John F. Kennedy International", city: "New York", country: "United States", latitude: 40.6413, longitude: -73.7781),
        departureDate: Date(),
        arrivalDate: Date().addingTimeInterval(5 * 3600),
        seatClass: .economy
    )
    let post = SocialPost(flight: flight, caption: "Amazing flight!")
    
    CommentsSheet(post: post)
}