
//
//  DeleteParkingView.swift
//  ParkSpot
//
//  Created by maria-cristina on 19/10/2026.
//

import SwiftUI

struct DeleteParkingView: View {

    let parking: ParkingSession
    // closure called when confirming deletion
    let onDelete: (UUID)  throws-> Void //(transmitem id ul)

    @Environment(\.dismiss) private var dismiss
    @State private var deleteError: String?
    
    
    var body: some View {

        VStack(spacing: 20) { //vertical stacking

            Text("Delete Parking")
                .font(.title)
                .bold() //view modifiers

            Text("Are you sure you want to delete \(parking.name)?") //string interpolation
                .multilineTextAlignment(.center)

            Button("Confirm Delete", role: .destructive) {
                do {
                    try onDelete(parking.id)
                    dismiss()
                } catch {
                    deleteError = error.localizedDescription
                    print("Parking delete failed: \(error)")
                }
            }

            .buttonStyle(.borderedProminent)
            .tint(.red)
            .controlSize(.large)
            
            
            Button("Cancel") {
                dismiss() //cerem inchiderea
            }
            .buttonStyle(.bordered)
            .tint(.gray)

        }
        .padding()
        .navigationTitle("Delete Parking")
        //transf existenta erorii in bool
        .alert("Delete Failed", isPresented: Binding( //create an alert window
            get: { deleteError != nil }, //daca apare sau nu alerta
            set: { if !$0 { deleteError = nil } } //daca alerta se inchide reseteaza eroarea
        )) {
            Button("OK", role: .cancel) {
                deleteError = nil  //permite utiliz sa o inchida
            }
        } message: {
            Text(deleteError ?? "An unknown error occurred.")
        }
    }
}

