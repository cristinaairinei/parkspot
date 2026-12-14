//
//  PendingOperation.swift
//  ParkSpot
//
//  Created by maria-cristina on 01/12/2026.
//

import Foundation
import SwiftData

//retine faptul ca parcarea trb trimisa ulterior catre server (ce trebuie sa facem cu ea pe server)
//Cu SwiftData, acestea rămân salvate chiar și după repornirea aplicației

@Model //we save the op in the local datab

class PendingOperation {
    
    @Attribute(.unique) var id: UUID
    var action: String // CREATE, UPDATE or DELETE
    var parkingId: UUID // parking affected by the operation
    var payload: Data? // parking data encoded as json
    var createdAt: Date // time when the operation was created

    init(
        action: String,
        parkingId: UUID,
        payload: Data? = nil
    ) {
        self.id = UUID()
        self.action = action
        self.parkingId = parkingId
        self.payload = payload
        self.createdAt = Date()
    }
}
