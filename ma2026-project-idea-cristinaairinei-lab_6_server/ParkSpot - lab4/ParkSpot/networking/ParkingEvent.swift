import Foundation

//notif about the events from the server
//transforma mesajul JSON primit de la server prin WebSocket într-un obiect Swift pe care îl putem utiliza în aplicație

struct ParkingEvent: Decodable, Sendable {
    
    let action: String
    let parking: ParkingDTO?
    let parkingId: UUID? 

    private enum CodingKeys: String, CodingKey { // defines the keys from the received json
        case action // type of operation
        case data // parking object or parking id
    }

    init(from decoder: Decoder) throws { // custom initializer for decoding json
        let container = try decoder.container(
            keyedBy: CodingKeys.self
        )

        action = try container.decode( // decodes the operation type
            String.self, // expected value is a string
            forKey: .action // reads the action field
        )

        if action == "DELETE" { // checks if the event is a deletion
            parkingId = try container.decode( // decodes the parking id
                UUID.self, // expected value is a uuid
                forKey: .data // reads the data field
            )
            parking = nil // no parking object is received

        } else { // handles create and update events
            
            // create and update contain the parking data
            parking = try container.decode( // decodes the parking object
                ParkingDTO.self, // expected value is a parking dto
                forKey: .data // reads the data field
            )
            parkingId = parking?.id // extracts the id from the parking
        }
    }
}
