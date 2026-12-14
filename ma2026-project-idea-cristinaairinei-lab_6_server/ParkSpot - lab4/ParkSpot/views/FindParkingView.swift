
import SwiftUI
import MapKit

struct FindParkingView: View {

    // Map camera position
    @State private var cameraPosition: MapCameraPosition = .automatic

    // Parking locations found on the map
    @State private var parkings: [MKMapItem] = []

    // Currently visible map region
    @State private var visibleRegion: MKCoordinateRegion?

    // Selected parking
    @State private var selectedParking: MKMapItem?

    // Search for parking locations
    
    private func searchParkings() async {

        guard let visibleRegion else { return }
        var searchRegion = visibleRegion

        searchRegion.span.latitudeDelta *= 3
        searchRegion.span.longitudeDelta *= 3
        // Search for parking points of interest
        let request = MKLocalPointsOfInterestRequest(
            coordinateRegion: visibleRegion
        )

        // Search only for parking locations
        request.pointOfInterestFilter = MKPointOfInterestFilter(
            including: [.parking]
        )

        let search = MKLocalSearch(request: request)

        do {
            let response = try await search.start()

            parkings = response.mapItems
            selectedParking = nil

            print("Found parkings: \(parkings.count)")

            for parking in parkings {
                print("Parking: \(parking.name ?? "Unknown")")
                print("Coordinates: \(parking.location.coordinate)")
            }

        } catch {
            print("Parking search failed: \(error.localizedDescription)")
        }
    }

    var body: some View {

        Map(position: $cameraPosition, selection: $selectedParking) {

            ForEach(parkings, id: \.self) { parking in

                Marker(item: parking)
                    .tag(parking)
            }
        }

        // Update the visible region when the map moves
        .onMapCameraChange(frequency: .onEnd) { context in
            visibleRegion = context.region
        }

        .safeAreaInset(edge: .bottom) {

            VStack {

                if let selectedParking {

                    Button("Get Directions") {

                        selectedParking.openInMaps(
                            launchOptions: [
                                MKLaunchOptionsDirectionsModeKey:
                                    MKLaunchOptionsDirectionsModeDriving
                            ]
                        )
                    }
                }

                Button("Search Parkings") {

                    Task {
                        await searchParkings()
                    }
                }
            }
            .buttonStyle(.borderedProminent)
            .padding()
        }

        .navigationTitle("Find Parking")
        .navigationBarTitleDisplayMode(.inline)
    }
}

