import SwiftUI
import SwiftData

struct PostCard: View {
    let post: SocialPost
    @Environment(\.modelContext) private var modelContext
    @State private var showingComments = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            PostHeader(post: post)
            
            // Flight Route Info
            FlightRouteInfo(flight: post.flight)
            
            // Caption
            if let caption = post.caption, !caption.isEmpty {
                Text(caption)
                    .font(.body)
                    .padding(.horizontal)
            }
            
            // Mini Route Visualization
            RoutePreview(flight: post.flight)
                .frame(height: 120)
                .cornerRadius(8)
                .padding(.horizontal)
            
            // Interaction Bar
            InteractionBar(post: post, showingComments: $showingComments)
            
            // Comments Preview
            if !post.interactions.filter({ $0.type == .comment }).isEmpty {
                CommentsPreview(post: post, showingComments: $showingComments)
            }
        }
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        .sheet(isPresented: $showingComments) {
            CommentsSheet(post: post)
        }
    }
}

struct PostHeader: View {
    let post: SocialPost
    
    var body: some View {
        HStack {
            Circle()
                .fill(.blue)
                .frame(width: 40, height: 40)
                .overlay(
                    Text("Y")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text("You")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(post.createdAt, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "airplane")
                .foregroundColor(.blue)
        }
        .padding(.horizontal)
        .padding(.top)
    }
}

struct FlightRouteInfo: View {
    let flight: Flight
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text(flight.departureAirport.iataCode)
                        .font(.title2)
                        .fontWeight(.bold)
                    Text(flight.departureAirport.city)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .foregroundColor(.blue)
                    .font(.title3)
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text(flight.arrivalAirport.iataCode)
                        .font(.title2)
                        .fontWeight(.bold)
                    Text(flight.arrivalAirport.city)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            HStack {
                Text(flight.departureDate, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text(DistanceCalculator.formatDistanceFull(DistanceCalculator.distanceForFlight(flight)))
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.blue)
                
                Spacer()
                
                Text(flight.durationFormatted)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal)
    }
}

struct RoutePreview: View {
    let flight: Flight
    
    var body: some View {
        Rectangle()
            .fill(Color(.systemGray6))
            .overlay(
                HStack {
                    Circle()
                        .fill(.blue)
                        .frame(width: 8, height: 8)
                    
                    Path { path in
                        path.move(to: CGPoint(x: 0, y: 0))
                        path.addCurve(to: CGPoint(x: 200, y: 0),
                                    control1: CGPoint(x: 50, y: -30),
                                    control2: CGPoint(x: 150, y: -30))
                    }
                    .stroke(.blue, style: StrokeStyle(lineWidth: 2, dash: [5]))
                    .frame(width: 200, height: 30)
                    
                    Circle()
                        .fill(.orange)
                        .frame(width: 8, height: 8)
                }
                .padding()
            )
    }
}

#Preview {
    // Create a sample post for preview
    let flight = Flight(
        departureAirport: Airport(iataCode: "LAX", icaoCode: "KLAX", name: "Los Angeles International", city: "Los Angeles", country: "United States", latitude: 33.9425, longitude: -118.4081),
        arrivalAirport: Airport(iataCode: "JFK", icaoCode: "KJFK", name: "John F. Kennedy International", city: "New York", country: "United States", latitude: 40.6413, longitude: -73.7781),
        departureDate: Date(),
        arrivalDate: Date().addingTimeInterval(5 * 3600),
        seatClass: .economy
    )
    let post = SocialPost(flight: flight, caption: "Cross-country adventure! ✈️")
    
    PostCard(post: post)
        .padding()
}