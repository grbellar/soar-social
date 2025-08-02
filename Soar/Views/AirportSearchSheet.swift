import SwiftUI
import SwiftData

struct AirportSearchSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var airports: [Airport]
    
    @State private var searchText = ""
    @Binding var selectedAirport: Airport?
    
    var filteredAirports: [Airport] {
        if searchText.isEmpty {
            return Array(airports.prefix(20))
        } else {
            return airports.filter { airport in
                airport.iataCode.localizedCaseInsensitiveContains(searchText) ||
                airport.icaoCode.localizedCaseInsensitiveContains(searchText) ||
                airport.name.localizedCaseInsensitiveContains(searchText) ||
                airport.city.localizedCaseInsensitiveContains(searchText) ||
                airport.country.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if airports.isEmpty {
                    VStack {
                        Text("Loading airports...")
                        ProgressView()
                            .padding()
                        Button("Load Airports") {
                            loadAirports()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                    .onAppear {
                        loadAirports()
                    }
                } else {
                    
                    List(filteredAirports) { airport in
                        Button(action: {
                            selectedAirport = airport
                            dismiss()
                        }) {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(airport.iataCode)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Text(airport.icaoCode)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Text(airport.name)
                                    .font(.subheadline)
                                    .foregroundColor(.primary)
                                Text(airport.cityCountry)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 2)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .searchable(text: $searchText, prompt: "Search airports...")
                }
            }
            .navigationTitle("Select Airport")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func loadAirports() {
        DataManager.shared.loadSampleData(context: modelContext)
    }
}

#Preview {
    AirportSearchSheet(selectedAirport: .constant(nil))
}