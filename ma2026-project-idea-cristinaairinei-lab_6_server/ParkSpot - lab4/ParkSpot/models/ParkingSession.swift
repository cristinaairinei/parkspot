
import Foundation
import SwiftData

@Model
class ParkingSession { //to make ParkingSession a persistent SwiftData model to work with in db

    @Attribute(.unique) var id: UUID
    var name: String
    var address: String
    var latitude: Double
    var longitude: Double
    var parkingType: String
    var startTime: Date
    var endTime: Date?
    var notes: String?

    init(
        id: UUID = UUID(), //the app generates unique ids at init
        name: String,
        address: String,
        latitude: Double,
        longitude: Double,
        parkingType: String,
        startTime: Date,
        endTime: Date? = nil,
        notes: String? = nil
    ) {
        self.id = id
        self.name = name
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
        self.parkingType = parkingType
        self.startTime = startTime
        self.endTime = endTime
        self.notes = notes
    }
}

