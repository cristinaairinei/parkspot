import Foundation

//data transfer object for comunication client-server
//what data we send
struct ParkingDTO: Codable, Sendable {
    //encodable+decodable(<=>serialization)
    
    var id: UUID? //for create, the server generates the id
    var name: String
    var address: String
    var latitude: Double
    var longitude: Double
    var parkingType: String
    var startTime: Date
    var endTime: Date?
    var notes: String?

    // convert local parking into a dto(pe thread ul principal)
    @MainActor
    init(parking: ParkingSession) {
        self.id = parking.id
        self.name = parking.name
        self.address = parking.address
        self.latitude = parking.latitude
        self.longitude = parking.longitude
        self.parkingType = parking.parkingType
        self.startTime = parking.startTime
        self.endTime = parking.endTime
        self.notes = parking.notes
    }

    // convert dto into a local parking
    @MainActor
    func toParkingSession() -> ParkingSession {
        return ParkingSession(
            id: id ?? UUID(),
            name: name,
            address: address,
            latitude: latitude,
            longitude: longitude,
            parkingType: parkingType,
            startTime: startTime,
            endTime: endTime,
            notes: notes
        )
    }
}
