import SwiftUI
import SwiftData

struct StatsView: View {
    @Query private var flights: [Flight]
    @StateObject private var statsCalculator = StatisticsCalculator.shared
    @State private var selectedTab: StatsTab = .overview
    @State private var statistics: TravelStatistics?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Tab Picker
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(StatsTab.allCases, id: \.self) { tab in
                            StatsTabChip(
                                tab: tab,
                                isSelected: selectedTab == tab
                            ) {
                                selectedTab = tab
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 12)
                
                // Content
                ScrollView {
                    if flights.isEmpty {
                        EmptyStatsView()
                    } else {
                        switch selectedTab {
                        case .overview:
                            OverviewStatsView(statistics: statistics)
                        case .geography:
                            GeographyStatsView(statistics: statistics)
                        case .flights:
                            FlightStatsView(statistics: statistics, flights: flights)
                        case .trends:
                            TrendsStatsView(statistics: statistics)
                        }
                    }
                }
            }
            .navigationTitle("Statistics")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: AchievementGalleryView()) {
                        Image(systemName: "trophy")
                    }
                }
            }
            .onAppear {
                updateStatistics()
            }
            .onChange(of: flights.count) { _ in
                updateStatistics()
            }
        }
    }
    
    private func updateStatistics() {
        statistics = statsCalculator.calculateStatistics(for: flights)
    }
}

enum StatsTab: String, CaseIterable {
    case overview = "Overview"
    case geography = "Geography"
    case flights = "Flights"
    case trends = "Trends"
    
    var iconName: String {
        switch self {
        case .overview: return "chart.bar"
        case .geography: return "globe"
        case .flights: return "airplane"
        case .trends: return "chart.line.uptrend.xyaxis"
        }
    }
}

struct StatsTabChip: View {
    let tab: StatsTab
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: tab.iconName)
                    .font(.caption)
                Text(tab.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.blue : Color.gray.opacity(0.2))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(16)
        }
    }
}

struct EmptyStatsView: View {
    var body: some View {
        VStack {
            Image(systemName: "chart.bar")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            Text("No Travel Data")
                .font(.title)
            Text("Add some flights to see your statistics")
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

struct OverviewStatsView: View {
    let statistics: TravelStatistics?
    
    var body: some View {
        LazyVStack(spacing: 20) {
            if let stats = statistics {
                // Main Stats
                VStack(spacing: 16) {
                    StatCard(
                        title: "Total Miles",
                        value: DistanceCalculator.formatDistanceFull(stats.totalMiles),
                        icon: "airplane",
                        color: .blue
                    )
                    
                    HStack(spacing: 16) {
                        StatCard(
                            title: "Flights",
                            value: "\(stats.totalFlights)",
                            icon: "list.number",
                            color: .green
                        )
                        
                        StatCard(
                            title: "Countries",
                            value: "\(stats.uniqueCountries)",
                            icon: "globe",
                            color: .orange
                        )
                    }
                    
                    HStack(spacing: 16) {
                        StatCard(
                            title: "Hours Flown",
                            value: String(format: "%.0f", stats.totalHoursFlown),
                            icon: "clock",
                            color: .purple
                        )
                        
                        StatCard(
                            title: "Continents",
                            value: "\(stats.uniqueContinents)",
                            icon: "globe.americas",
                            color: .red
                        )
                    }
                }
                .padding(.horizontal)
                
                // Records Section
                PersonalRecordsView(statistics: stats)
            }
        }
        .padding(.vertical)
    }
}

struct PersonalRecordsView: View {
    let statistics: TravelStatistics
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Personal Records")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.horizontal)
            
            VStack(spacing: 12) {
                RecordCard(
                    title: "Longest Flight",
                    value: DistanceCalculator.formatDistanceFull(statistics.longestFlight),
                    subtitle: statistics.longestRoute,
                    icon: "airplane.departure",
                    color: .blue
                )
                
                RecordCard(
                    title: "Average Distance",
                    value: DistanceCalculator.formatDistanceFull(statistics.averageFlightDistance),
                    subtitle: "Per flight",
                    icon: "ruler",
                    color: .green
                )
                
                RecordCard(
                    title: "Busiest Month",
                    value: statistics.busiestMonth,
                    subtitle: "Most flights taken",
                    icon: "calendar",
                    color: .orange
                )
                
                RecordCard(
                    title: "Favorite Aircraft",
                    value: statistics.favoriteAircraft,
                    subtitle: "Most frequently flown",
                    icon: "airplane.circle",
                    color: .purple
                )
            }
            .padding(.horizontal)
        }
    }
}

struct RecordCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.headline)
                    .fontWeight(.bold)
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct FlightRecordCard: View {
    let title: String
    let flight: Flight
    let distance: Double
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(color)
            
            HStack {
                VStack(alignment: .leading) {
                    Text(flight.routeName)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text("\(flight.departureAirport.cityCountry) → \(flight.arrivalAirport.cityCountry)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text(DistanceCalculator.formatDistanceFull(distance))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text(flight.departureDate, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    StatsView()
}