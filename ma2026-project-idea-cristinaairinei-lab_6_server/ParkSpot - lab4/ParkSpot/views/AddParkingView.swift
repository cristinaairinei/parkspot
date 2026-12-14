//
//  AddParkingView.swift
//  ParkSpot
//
//  Created by maria-cristina on 12/10/2026.
//

import SwiftUI

struct AddParkingView: View {
    
    var parkingToEdit: ParkingSession? = nil //primeste tipul ParkingSession for editing / nil for adding
    var onSave: (ParkingSession) throws -> Void //o propr de tip functie care nu return nmc (closure)
    
    // state:property wrapper care permite swift ui sa gestioneze starea
    @State private var locationManager = LocationManager() //we call the initializer
    @State private var showMap = false
    @State private var selectedLatitude: Double?
    @State private var selectedLongitude: Double?
    @State private var useCurrentLocation = false
    @State private var saveError: String? //mes erorii
    
    
    //environment: citirea unei valori din swiftUI
    @Environment(\.dismiss) private var dismiss // actiunea de inchidere a formularului curent
    
    //form data
    @State private var parkingName = ""
    @State private var address = ""
    @State private var parkingType = "Free"
    @State private var startTime = Date()
    @State private var endTime: Date? = nil
    @State private var hasEndTime = false
    @State private var notes = ""
    
    
    init( //contructor (initializat la crearea unei instante)
        
        parkingToEdit: ParkingSession? = nil,
        onSave: @escaping (ParkingSession) throws -> Void) //escaping means that the val can be saved and used later
    //we save the closure in onsave and the obj will be saved when the user presses the Button
    
    {
        self.parkingToEdit = parkingToEdit //current instance <=> this.
        self.onSave = onSave
        
        _parkingName = State(initialValue: parkingToEdit?.name ?? "") //_ pt ca vrem sa config val init:wrapper @State
        _address = State(initialValue: parkingToEdit?.address ?? "")
        _parkingType = State(initialValue: parkingToEdit?.parkingType ?? "Free")
        _startTime = State(initialValue: parkingToEdit?.startTime ?? Date())
        _endTime = State(initialValue: parkingToEdit?.endTime)
        _hasEndTime = State(initialValue: parkingToEdit?.endTime != nil)
        _notes = State(initialValue: parkingToEdit?.notes ?? "")
        
        //optional chaining? & coalescing chaining??
    }
    
    
    
    private var gpsLocationReady: Bool {
        locationManager.latitude != nil &&
        locationManager.longitude != nil
        
    }//computed property of the current state calc at every reading
    // equivalent
    // private func isGPSReady() -> Bool {
    // locationManager.latitude != nil &&
    //locationManager.longitude != nil
    
    
    
    var body: some View {
        Form {
            Section("Parking Details") {
                TextField("Parking Name", text: $parkingName) // binding for TextField
                //@state <->$binding<->textfield (textfield poate citi si modif in timp real valoarea)
                
                TextField("Parking Address", text: $address)
                
                Picker("Parking Type", selection: $parkingType) {
                    Text("Free").tag("Free") // creates the text and associates the value
                    Text("Paid").tag("Paid")
                }
                
                Button("Use Current Location") {
                    // The user explicitly chooses GPS instead of the map location
                    selectedLatitude = nil
                    selectedLongitude = nil
                    useCurrentLocation = true
                    
                    locationManager.requestLocationPermission()//closure executes when the user presses the button
                }
                .foregroundStyle(.blue)
                
                // Show whether GPS coordinates have been received
                if useCurrentLocation {
                    if gpsLocationReady {
                        Text("Current location received")
                            .foregroundStyle(.green)
                    } else {
                        Text("Waiting for current location...")
                            .foregroundStyle(.secondary)
                    }
                }
                
                Button("Choose on Map") {
                    showMap = true}}//closure button
               .foregroundStyle(.blue)
            
            
            
            Section("Parking Time") {
                DatePicker("Start Time",
                           selection: $startTime,
                           displayedComponents: [.date, .hourAndMinute]
                )
                
                Toggle("Parking Finished", isOn: $hasEndTime) // comutator (t/f)
                
                if hasEndTime {
                    DatePicker("End Time",
                               selection: Binding(
                                get: { //closure
                                    max(endTime ?? startTime, startTime)
                                },
                                set: { endTime = $0 } //not a binding (first argument)
                               ),
                               in: startTime..., //permite date din interval incepand cu start time
                               displayedComponents: [.date, .hourAndMinute])
                }
            }
            
            
            Section("Additional Information") {
                TextField("Notes (optional)",
                          text: $notes,
                          axis: .vertical
                )
                .lineLimit(3...5)
            }
            
            
            
            Section {
                Button(parkingToEdit == nil ? "Save Parking" : "Update Parking") { //action closure:codul e exec la apasarea butonului
                    
                    // Coordinates are changed only once when the user selects a new location (in aceasta exec Save)
                    let latitude: Double
                    let longitude: Double
                    
                    if let selectedLatitude,
                       let selectedLongitude {
                        //manually selected map location
                        latitude = selectedLatitude
                        longitude = selectedLongitude
                    }
                    
                    else if useCurrentLocation,
                            let gpsLatitude = locationManager.latitude,
                            let gpsLongitude = locationManager.longitude {
                        //explicitly requested GPS location
                        latitude = gpsLatitude
                        longitude = gpsLongitude
                    }
                    
                    else {
                        //existing parking coordinates or 0.0
                        latitude = parkingToEdit?.latitude ?? 0.0
                        longitude = parkingToEdit?.longitude ?? 0.0
                    }
                    
                    
                    let newParking = ParkingSession( // nu avem nevoie sa modificam dupa creare
                        id: parkingToEdit?.id ?? UUID(), //create:generates a new id/ edit: keeps the id
                        name: parkingName,
                        address: address,
                        latitude: latitude,
                        longitude: longitude,
                        parkingType: parkingType,
                        startTime: startTime,
                        endTime: hasEndTime ? max(endTime ?? startTime, startTime) : nil, //ternar operator
                        notes: notes.isEmpty ? nil : notes
                    )
                    
                    do {
                        try onSave(newParking)
                        dismiss()//formularul se închide doar dacă salvarea reușește. Dacă apare o eroare, rămâne deschis și afișează un mesaj.
                    } catch {
                        saveError = error.localizedDescription
                        print("Parking save failed: \(error)")
                    }
                }
                
                .buttonStyle(.borderedProminent)
                .tint(.blue)
                .controlSize(.large)
                
                .disabled(
                    parkingName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                    address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                    (useCurrentLocation && !gpsLocationReady) //nu func butonul
                )
            }
        }
        .navigationTitle(parkingToEdit == nil ? "Add Parking" : "Edit Parking") // . -> modificatori
        
        
        .sheet(isPresented: $showMap) {
            //construieste un ecran peste cel curent
            ParkingMapView { coordinate in //sheet opens parkingmapview->ii ofera un closure lui parkmapview
                selectedLatitude = coordinate.latitude
                selectedLongitude = coordinate.longitude
                
                // A manually selected location takes priority over GPS
                useCurrentLocation = false
                showMap = false
            } //trailing closure
        }
        .alert("Save Failed", isPresented: Binding(
            get: { saveError != nil },
            set: { if !$0 { saveError = nil } }
        )) {
            Button("OK", role: .cancel) {
                saveError = nil
            }
        } message: {
            Text(saveError ?? "An unknown error occurred.")
        }
    }
}

#Preview {
    NavigationStack {
        AddParkingView(onSave: { newParking in  //primeste parcarea si o afiseaza in consola
            print(newParking.name)
        })
    }
}
