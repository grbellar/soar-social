import SwiftUI
import SwiftData

struct AddFlightView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var departureAirport: Airport?
    @State private var arrivalAirport: Airport?
    @State private var departureDate = Date()
    @State private var arrivalDate = Date().addingTimeInterval(3600 * 2) // 2 hours later
    @State private var aircraftType = ""
    @State private var flightNumber = ""
    @State private var selectedSeatClass: SeatClass = .economy
    @State private var notes = ""
    @State private var shareToFeed = false
    @State private var socialCaption = ""
    
    @State private var showingDepartureAirportSearch = false
    @State private var showingArrivalAirportSearch = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Route") {
                    // Departure Airport
                    Button(action: {
                        showingDepartureAirportSearch = true
                    }) {
                        HStack {
                            Text("From")
                                .foregroundColor(.primary)
                            Spacer()
                            if let airport = departureAirport {
                                VStack(alignment: .trailing) {
                                    Text(airport.iataCode)
                                        .font(.headline)
                                    Text(airport.cityCountry)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            } else {
                                Text("Select Airport")
                                    .foregroundColor(.secondary)
                            }
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                    
                    // Arrival Airport
                    Button(action: {
                        showingArrivalAirportSearch = true
                    }) {
                        HStack {
                            Text("To")
                                .foregroundColor(.primary)
                            Spacer()
                            if let airport = arrivalAirport {
                                VStack(alignment: .trailing) {
                                    Text(airport.iataCode)
                                        .font(.headline)
                                    Text(airport.cityCountry)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            } else {
                                Text("Select Airport")
                                    .foregroundColor(.secondary)
                            }
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                }
                
                Section("Schedule") {
                    DatePicker("Departure", selection: $departureDate, displayedComponents: [.date, .hourAndMinute])
                    DatePicker("Arrival", selection: $arrivalDate, displayedComponents: [.date, .hourAndMinute])
                }
                
                Section("Flight Details") {
                    TextField("Aircraft Type (Optional)", text: $aircraftType)
                        .textInputAutocapitalization(.words)
                    
                    TextField("Flight Number (Optional)", text: $flightNumber)
                        .textInputAutocapitalization(.characters)
                    
                    Picker("Seat Class", selection: $selectedSeatClass) {
                        ForEach(SeatClass.allCases) { seatClass in
                            Text(seatClass.displayName)
                                .tag(seatClass)
                        }
                    }
                }
                
                Section("Notes") {
                    TextField("Additional notes (Optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section("Social") {
                    Toggle("Share to Feed", isOn: $shareToFeed)
                    
                    if shareToFeed {
                        TextField("Add a caption...", text: $socialCaption, axis: .vertical)
                            .lineLimit(2...4)
                    }
                }
                
                Section {
                    Button(action: saveFlight) {
                        HStack {
                            Spacer()
                            Text("Save Flight")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!canSaveFlight)
                }
            }
            .navigationTitle("Add Flight")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingDepartureAirportSearch) {
                AirportSearchSheet(selectedAirport: $departureAirport)
            }
            .sheet(isPresented: $showingArrivalAirportSearch) {
                AirportSearchSheet(selectedAirport: $arrivalAirport)
            }
            .alert("Success", isPresented: $showingAlert) {
                Button("OK") {
                    clearForm()
                }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private var canSaveFlight: Bool {
        departureAirport != nil &&
        arrivalAirport != nil &&
        departureDate < arrivalDate
    }
    
    private func saveFlight() {
        guard let depAirport = departureAirport,
              let arrAirport = arrivalAirport else { return }
        
        let flight = Flight(
            departureAirport: depAirport,
            arrivalAirport: arrAirport,
            departureDate: departureDate,
            arrivalDate: arrivalDate,
            aircraftType: aircraftType.isEmpty ? nil : aircraftType,
            flightNumber: flightNumber.isEmpty ? nil : flightNumber,
            seatClass: selectedSeatClass,
            notes: notes.isEmpty ? nil : notes
        )
        
        modelContext.insert(flight)
        
        // Create social post if sharing is enabled
        if shareToFeed {
            let socialPost = SocialPost(
                flight: flight,
                caption: socialCaption.isEmpty ? nil : socialCaption
            )
            modelContext.insert(socialPost)
        }
        
        do {
            try modelContext.save()
            let message = shareToFeed ? 
                "Flight from \(depAirport.iataCode) to \(arrAirport.iataCode) saved and shared to feed!" :
                "Flight from \(depAirport.iataCode) to \(arrAirport.iataCode) saved successfully!"
            alertMessage = message
            showingAlert = true
        } catch {
            print("Error saving flight: \(error)")
        }
    }
    
    private func clearForm() {
        departureAirport = nil
        arrivalAirport = nil
        departureDate = Date()
        arrivalDate = Date().addingTimeInterval(3600 * 2)
        aircraftType = ""
        flightNumber = ""
        selectedSeatClass = .economy
        notes = ""
        shareToFeed = false
        socialCaption = ""
    }
}

#Preview {
    AddFlightView()
}