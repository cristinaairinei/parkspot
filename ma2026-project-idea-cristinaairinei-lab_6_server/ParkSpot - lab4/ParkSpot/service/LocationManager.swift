//
//  LocationManager.swift
//  ParkSpot
//
//

import Foundation
import CoreLocation
import Observation


@Observable //macro swift:permite ui ului sa vada mdif propr unui ob

class LocationManager: NSObject, CLLocationManagerDelegate {
//o clasă care moștenește NSObject și respectă protocolul CLLocationManagerDelegate, astfel încât să poată primi si gestiona evenimente de la delegate
    
    private let manager = CLLocationManager() //obiect pe care il folosim (instanta)
    private(set) var latitude: Double? //set means that other parts of the app can read the val but only loc can modify
    private(set) var longitude: Double?
    
    
    override init() { //suprascriem init mostenit locm de la LOCM
        super.init()
        manager.delegate = self //cand manager(cllocm) primeste inf le transmite instantei curente(locm)
      
    }
    
    
    func requestLocationPermission() { //request location (not delegate)
        switch manager.authorizationStatus { //actual state
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation() //actualiz a aplicatiei

        case .notDetermined:
            manager.requestWhenInUseAuthorization()

        case .denied, .restricted:
            print("Location access is not available")

        @unknown default: //eventualele noi stari
            break
        }
    }
    
    
    
    func requestCurrentLocation() { //current location
        manager.requestLocation()
    }
    
    
    
    func locationManager(  //method from CLLLOCMANAGER
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation] //obiect de tip cll
    ) {
        guard let location = locations.last else { //ultima locatie din array
            return
        }

        latitude = location.coordinate.latitude
        longitude = location.coordinate.longitude

        print("Latitude: \(latitude ?? 0)")
        print("Longitude: \(longitude ?? 0)") //extragem datele locatiei
    }

    
    func locationManager( //gestionarea erorilor, same delegate method
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        print("Location error: \(error.localizedDescription)")
    }
    
    
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) { //change of permission
        switch manager.authorizationStatus {
            
        case .authorizedWhenInUse, .authorizedAlways:
            print("Location permission granted")
            manager.requestLocation()

        case .denied, .restricted:
            print("Location permission denied")

        case .notDetermined:
            print("Location permission not determined")

        @unknown default:
            break
        }
    }
    
 //delegate sunt apelate de corelocation
}

