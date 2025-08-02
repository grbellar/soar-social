import SwiftUI
import MapKit
import SwiftData

struct MapView: View {
    @Query private var flights: [Flight]
    @State private var cameraPosition = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 20, longitude: 0),
            span: MKCoordinateSpan(latitudeDelta: 120, longitudeDelta: 120)
        )
    )
    
    var body: some View {
        NavigationView {
            Map(position: $cameraPosition) {
                ForEach(flights) { flight in
                    FlightRouteOverlay(flight: flight)
                    
                    Annotation(flight.departureAirport.iataCode, 
                              coordinate: CLLocationCoordinate2D(
                                latitude: flight.departureAirport.latitude,
                                longitude: flight.departureAirport.longitude
                              )) {
                        AirportAnnotationView(airport: flight.departureAirport)
                    }
                    
                    Annotation(flight.arrivalAirport.iataCode, 
                              coordinate: CLLocationCoordinate2D(
                                latitude: flight.arrivalAirport.latitude,
                                longitude: flight.arrivalAirport.longitude
                              )) {
                        AirportAnnotationView(airport: flight.arrivalAirport)
                    }
                }
            }
            .mapStyle(.standard(elevation: .realistic))
            .navigationTitle("Flight Routes")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Reset View") {
                        withAnimation(.easeInOut(duration: 1.0)) {
                            cameraPosition = MapCameraPosition.region(
                                MKCoordinateRegion(
                                    center: CLLocationCoordinate2D(latitude: 20, longitude: 0),
                                    span: MKCoordinateSpan(latitudeDelta: 120, longitudeDelta: 120)
                                )
                            )
                        }
                    }
                }
            }
        }
    }
}

struct FlightRouteOverlay: MapContent {
    let flight: Flight
    
    var body: some MapContent {
        MapPolyline(coordinates: greatCircleCoordinates(
            from: CLLocationCoordinate2D(
                latitude: flight.departureAirport.latitude,
                longitude: flight.departureAirport.longitude
            ),
            to: CLLocationCoordinate2D(
                latitude: flight.arrivalAirport.latitude,
                longitude: flight.arrivalAirport.longitude
            )
        ))
        .stroke(.blue, style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [10, 5]))
    }
    
    private func greatCircleCoordinates(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> [CLLocationCoordinate2D] {
        let numPoints = 100
        var coordinates: [CLLocationCoordinate2D] = []
        
        let lat1 = from.latitude * .pi / 180
        let lon1 = from.longitude * .pi / 180
        let lat2 = to.latitude * .pi / 180
        let lon2 = to.longitude * .pi / 180
        
        let cosLat1 = cos(lat1)
        let cosLat2 = cos(lat2)
        let sinLat1 = sin(lat1)
        let sinLat2 = sin(lat2)
        let deltaLon = lon2 - lon1
        
        let distance = acos(max(-1, min(1, sinLat1 * sinLat2 + cosLat1 * cosLat2 * cos(deltaLon))))
        
        // Handle case where points are the same or antipodal
        guard distance > 0.001 else {
            return [from, to]
        }
        
        for i in 0...numPoints {
            let fraction = Double(i) / Double(numPoints)
            let a = sin((1 - fraction) * distance) / sin(distance)
            let b = sin(fraction * distance) / sin(distance)
            
            let x = a * cosLat1 * cos(lon1) + b * cosLat2 * cos(lon2)
            let y = a * cosLat1 * sin(lon1) + b * cosLat2 * sin(lon2)
            let z = a * sinLat1 + b * sinLat2
            
            let lat = atan2(z, sqrt(x * x + y * y))
            let lon = atan2(y, x)
            
            coordinates.append(CLLocationCoordinate2D(
                latitude: lat * 180 / .pi,
                longitude: lon * 180 / .pi
            ))
        }
        
        return coordinates
    }
}

struct AirportAnnotationView: View {
    let airport: Airport
    
    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: "airplane.circle.fill")
                .foregroundColor(.blue)
                .background(Color.white)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color.blue, lineWidth: 2)
                )
            
            Text(airport.iataCode)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
                .padding(.horizontal, 4)
                .padding(.vertical, 2)
                .background(Color.white.opacity(0.8))
                .cornerRadius(4)
        }
    }
}

#Preview {
    MapView()
}