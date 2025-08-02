import SwiftUI

struct GeographyStatsView: View {
    let statistics: TravelStatistics?
    
    var body: some View {
        LazyVStack(spacing: 20) {
            if let stats = statistics {
                // Continent Breakdown
                VStack(alignment: .leading, spacing: 12) {
                    Text("Continent Distribution")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                    
                    VStack(spacing: 8) {
                        ForEach(Array(stats.continentBreakdown.keys.sorted()), id: \.self) { continent in
                            ContinentRow(
                                continent: continent,
                                visits: stats.continentBreakdown[continent] ?? 0
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Top Countries
                VStack(alignment: .leading, spacing: 12) {
                    Text("Top Countries")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                    
                    ForEach(Array(stats.topCountries.prefix(5)), id: \.country) { countryData in
                        CountryRow(
                            country: countryData.country,
                            flights: countryData.flights
                        )
                    }
                    .padding(.horizontal)
                }
                
                // Top Airports
                VStack(alignment: .leading, spacing: 12) {
                    Text("Most Visited Airports")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                    
                    ForEach(Array(stats.topAirports.prefix(5)), id: \.airport) { airportData in
                        AirportRow(
                            airport: airportData.airport,
                            flights: airportData.flights
                        )
                    }
                    .padding(.horizontal)
                }
            }
        }
        .padding(.vertical)
    }
}

struct FlightStatsView: View {
    let statistics: TravelStatistics?
    let flights: [Flight]
    
    var body: some View {
        LazyVStack(spacing: 20) {
            if let stats = statistics {
                // Class Distribution
                VStack(alignment: .leading, spacing: 12) {
                    Text("Seat Class Distribution")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                    
                    VStack(spacing: 8) {
                        ForEach(Array(stats.classDistribution.keys), id: \.self) { seatClass in
                            SeatClassRow(
                                seatClass: seatClass,
                                count: stats.classDistribution[seatClass] ?? 0,
                                total: stats.totalFlights
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Aircraft Types
                VStack(alignment: .leading, spacing: 12) {
                    Text("Aircraft Types")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                    
                    ForEach(Array(stats.aircraftTypes.keys.prefix(5)), id: \.self) { aircraft in
                        AircraftRow(
                            aircraft: aircraft,
                            flights: stats.aircraftTypes[aircraft] ?? 0
                        )
                    }
                    .padding(.horizontal)
                }
                
                // Flight Records
                FlightRecordsView(statistics: stats)
            }
        }
        .padding(.vertical)
    }
}

struct TrendsStatsView: View {
    let statistics: TravelStatistics?
    
    var body: some View {
        LazyVStack(spacing: 20) {
            if let stats = statistics {
                // Monthly Pattern
                VStack(alignment: .leading, spacing: 12) {
                    Text("Monthly Flying Pattern")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(1...12, id: \.self) { month in
                                let flightCount = stats.monthlyPattern[month] ?? 0
                                MonthBar(
                                    month: Calendar.current.shortMonthSymbols[month - 1],
                                    count: flightCount,
                                    maxCount: stats.monthlyPattern.values.max() ?? 1
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                // Yearly Trends
                if stats.yearlyTrends.count > 1 {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Yearly Miles Trend")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(.horizontal)
                        
                        VStack(spacing: 8) {
                            ForEach(Array(stats.yearlyTrends.keys.sorted()), id: \.self) { year in
                                YearRow(
                                    year: year,
                                    miles: stats.yearlyTrends[year] ?? 0
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                // Distance Analysis
                DistanceAnalysisView(statistics: stats)
            }
        }
        .padding(.vertical)
    }
}

// MARK: - Supporting Views

struct CountryRow: View {
    let country: String
    let flights: Int
    
    var body: some View {
        HStack {
            Text(country)
                .font(.subheadline)
                .fontWeight(.medium)
            Spacer()
            Text("\(flights) flights")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
        }
        .padding(.vertical, 4)
    }
}

struct AirportRow: View {
    let airport: String
    let flights: Int
    
    var body: some View {
        HStack {
            Text(airport)
                .font(.subheadline)
                .fontWeight(.medium)
                .fontDesign(.monospaced)
            Spacer()
            Text("\(flights) visits")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(8)
        }
        .padding(.vertical, 4)
    }
}

struct AircraftRow: View {
    let aircraft: String
    let flights: Int
    
    var body: some View {
        HStack {
            Image(systemName: "airplane")
                .foregroundColor(.gray)
                .frame(width: 20)
            
            Text(aircraft)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Spacer()
            
            Text("\(flights)")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.purple.opacity(0.1))
                .cornerRadius(8)
        }
        .padding(.vertical, 4)
    }
}

struct FlightRecordsView: View {
    let statistics: TravelStatistics
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Flight Analysis")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.horizontal)
            
            VStack(spacing: 8) {
                RecordCard(
                    title: "Longest Flight",
                    value: DistanceCalculator.formatDistanceFull(statistics.longestFlight),
                    subtitle: "Single flight distance",
                    icon: "arrow.up.right",
                    color: .blue
                )
                
                RecordCard(
                    title: "Shortest Flight",
                    value: DistanceCalculator.formatDistanceFull(statistics.shortestFlight),
                    subtitle: "Minimum distance",
                    icon: "arrow.down.right",
                    color: .green
                )
                
                RecordCard(
                    title: "Average Flight",
                    value: DistanceCalculator.formatDistanceFull(statistics.averageFlightDistance),
                    subtitle: "Typical distance",
                    icon: "arrow.right",
                    color: .orange
                )
            }
            .padding(.horizontal)
        }
    }
}

struct DistanceAnalysisView: View {
    let statistics: TravelStatistics
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Distance Analysis")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.horizontal)
            
            VStack(spacing: 8) {
                DistanceCard(
                    category: "Short Haul",
                    description: "< 1,500 miles",
                    color: .green
                )
                
                DistanceCard(
                    category: "Medium Haul",
                    description: "1,500 - 4,000 miles",
                    color: .orange
                )
                
                DistanceCard(
                    category: "Long Haul",
                    description: "> 4,000 miles",
                    color: .red
                )
            }
            .padding(.horizontal)
        }
    }
}

struct DistanceCard: View {
    let category: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack {
            Rectangle()
                .fill(color)
                .frame(width: 4)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(category)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct ContinentRow: View {
    let continent: String
    let visits: Int
    
    var body: some View {
        HStack {
            Text(continent)
                .font(.subheadline)
                .fontWeight(.medium)
            Spacer()
            Text("\(visits)")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
        }
        .padding(.vertical, 4)
    }
}

struct SeatClassRow: View {
    let seatClass: SeatClass
    let count: Int
    let total: Int
    
    private var percentage: Double {
        total > 0 ? Double(count) / Double(total) * 100 : 0
    }
    
    var body: some View {
        HStack {
            Circle()
                .fill(seatClass.color)
                .frame(width: 8, height: 8)
            
            Text(seatClass.displayName)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(count)")
                    .font(.caption)
                    .fontWeight(.medium)
                Text(String(format: "%.0f%%", percentage))
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct MonthBar: View {
    let month: String
    let count: Int
    let maxCount: Int
    
    private var barHeight: CGFloat {
        maxCount > 0 ? CGFloat(count) / CGFloat(maxCount) * 100 : 0
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(count)")
                .font(.caption2)
                .foregroundColor(.secondary)
            
            Rectangle()
                .fill(.blue)
                .frame(width: 20, height: max(barHeight, 2))
                .cornerRadius(2)
            
            Text(month)
                .font(.caption2)
                .foregroundColor(.secondary)
                .rotationEffect(.degrees(-45))
        }
        .frame(height: 120)
    }
}

struct YearRow: View {
    let year: Int
    let miles: Double
    
    var body: some View {
        HStack {
            Text("\(year)")
                .font(.subheadline)
                .fontWeight(.medium)
            Spacer()
            Text(DistanceCalculator.formatDistanceFull(miles))
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.green.opacity(0.1))
                .cornerRadius(8)
        }
        .padding(.vertical, 4)
    }
}

extension SeatClass {
    var color: Color {
        switch self {
        case .economy: return .blue
        case .premiumEconomy: return .green
        case .business: return .orange
        case .first: return .purple
        }
    }
}