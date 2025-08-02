import SwiftUI
import SwiftData

struct SocialFeedView: View {
    @Query(sort: \SocialPost.createdAt, order: .reverse) private var posts: [SocialPost]
    @Environment(\.modelContext) private var modelContext
    @State private var isRefreshing = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 16) {
                    if posts.isEmpty {
                        EmptyFeedView()
                    } else {
                        ForEach(posts) { post in
                            PostCard(post: post)
                                .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Flight Feed")
            .refreshable {
                await refreshFeed()
            }
        }
    }
    
    private func refreshFeed() async {
        isRefreshing = true
        // Simulate network refresh delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        isRefreshing = false
    }
}

struct EmptyFeedView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "airplane.circle")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No flights shared yet")
                .font(.title2)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            Text("Share your first flight to see it here!")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 100)
    }
}

#Preview {
    SocialFeedView()
}