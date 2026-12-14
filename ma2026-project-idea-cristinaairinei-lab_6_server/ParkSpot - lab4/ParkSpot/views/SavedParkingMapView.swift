//
//  SavedParkingMapView.swift
//  ParkSpot
//
//  Created by maria-cristina on 18/10/2026.
//

import SwiftUI
import MapKit
import CoreLocation


struct SavedParkingMapView: View {

    var parking: ParkingSession //parcare deja salvata->button get directions spre apple maps
    var body: some View {
        
        Map(initialPosition: .region(  //stabilim poz initiala a hartii
            MKCoordinateRegion( //contruim regiunea
                center: CLLocationCoordinate2D( //in center luam coord parcarii
                    latitude: parking.latitude,
                    longitude: parking.longitude
                ),
                span: MKCoordinateSpan( //cat de mare e zona vizibila din jur
                    latitudeDelta: 0.01,
                    longitudeDelta: 0.01
                )
            )
        )) { //tailing closure ul lui map
            Marker(
                parking.name,
                coordinate: CLLocationCoordinate2D(
                    latitude: parking.latitude,
                    longitude: parking.longitude
                )
            )  //afisam markerul
        }
        
        .safeAreaInset(edge: .bottom) {
            Button("Get Directions") {
                let destination = MKMapItem( //cream un obiect pt destinatie
                    location: CLLocation(
                        latitude: parking.latitude,
                        longitude: parking.longitude
                    ),
                    address: nil //nu furnizam separat nimic despre adresa
                )

                destination.name = parking.name

                destination.openInMaps( //metoda care deschide
                    launchOptions: [
                        MKLaunchOptionsDirectionsModeKey:
                            MKLaunchOptionsDirectionsModeWalking
                    ]
                )
            }
            .buttonStyle(.borderedProminent)
            .padding()
        }
        .navigationTitle(parking.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
