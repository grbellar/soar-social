import SwiftUI
import SwiftData

struct FlightsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Flight.departureDate, order: .reverse) private var flights: [Flight]
    
    var body: some View {
        NavigationView {
            Group {
                if flights.isEmpty {
                    VStack {
                        Image(systemName: "airplane")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        Text("No Flights Yet")
                            .font(.title)
                        Text("Add your first flight to get started")
                            .foregroundColor(.secondary)
                        Button("Add Sample Data") {
                            addSampleData()
                        }
                        .buttonStyle(.borderedProminent)
                        .padding()
                    }
                } else {
                    List {
                        ForEach(flights) { flight in
                            FlightRowView(flight: flight)
                        }
                        .onDelete(perform: deleteFlights)
                    }
                }
            }
            .navigationTitle("Flights")
        }
    }
    
    private func addSampleData() {
        DataManager.shared.loadSampleData(context: modelContext)
        try? modelContext.save()
    }
    
    private func deleteFlights(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(flights[index])
            }
        }
    }
}

struct FlightRowView: View {
    let flight: Flight
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(flight.routeName)
                    .font(.headline)
                Spacer()
                Text(flight.seatClass.displayName)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(8)
            }
            
            HStack {
                VStack(alignment: .leading) {
                    Text(flight.departureAirport.cityCountry)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text(flight.arrivalAirport.cityCountry)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text(flight.departureDate, style: .date)
                        .font(.subheadline)
                    Text(flight.durationFormatted)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if let flightNumber = flight.flightNumber {
                Text("Flight \(flightNumber) • \(flight.aircraftType)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    FlightsView()
}