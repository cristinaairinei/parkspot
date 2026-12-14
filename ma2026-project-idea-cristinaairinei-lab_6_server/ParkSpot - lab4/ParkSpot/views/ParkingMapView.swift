//
//  ParkingMapView.swift
//  ParkSpot
//
//

import SwiftUI
import MapKit

struct ParkingMapView: View {

    @State private var selectedLocation: CLLocationCoordinate2D?  //va pastra coord punct pe harta(lat+long)
    
    var onLocationSelected: (CLLocationCoordinate2D) -> Void //closure:cand user confirma atunci trm datele catre ecr care a deschis harta(addparkingmap)

    var body: some View {
        
        MapReader { proxy in //trailing closure that gets:proxy obj (helps modif the selectedloc in geograph coord)
            Map {
                if let selectedLocation {
                    Marker("Selected Parking", coordinate: selectedLocation) //afisarea markerului
                }
            }
                .onTapGesture { position in
                    if let coordinate = proxy.convert(position, from: .local) {
                        selectedLocation = coordinate //actualiz harta 
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    Button("Confirm Location") {
                        if let selectedLocation {
                            onLocationSelected(selectedLocation) //trm coord catre formularul de add
                            
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(selectedLocation == nil)
                    .padding()
                }
        }
    }
}
