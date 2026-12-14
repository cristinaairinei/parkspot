//
//  EditParkingView.swift
//  ParkSpot
//
//  Created by maria-cristina on 12/10/2026.
//

import SwiftUI

struct EditParkingView: View { //reutilizam formularul

    let parking: ParkingSession //property
    let onSave: (ParkingSession) throws -> Void

    var body: some View {
        AddParkingView(parkingToEdit: parking) 
        { updatedParking in
            try onSave(updatedParking)
        }
    }
}
