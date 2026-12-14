import Foundation
import SwiftData

//gestioneaza baza de date locala

@MainActor
class ParkingRepository {

    private let context: ModelContext //lucram direct cu db
    init(context: ModelContext) {
        self.context = context
    }

    func add(_ parking: ParkingSession) throws {
        context.insert(parking)

        do {
            try saveOperation("CREATE", parking: parking)
            try context.save() //parking + pending
            print("Parking added locally: \(parking.id)")
            
        } catch {
            context.rollback()
            print("Error adding parking: \(error)")
            throw error
        }
    }


    func update(_ parking: ParkingSession) throws {
        do {
            try saveOperation("UPDATE", parking: parking)
            try context.save()
            print("Parking updated locally: \(parking.id)")
        } catch {
            context.rollback()
            print("Error updating parking: \(error)")
            throw error
        }
    }


    func delete(id: UUID) throws {
        do {
            let descriptor = FetchDescriptor<ParkingSession>()
            guard let parking = try context.fetch(descriptor)
                .first(where: { $0.id == id }) else {
                throw ParkingDeleteError.notFound
            }

            let operation = PendingOperation(
                action: "DELETE",
                parkingId: id
            )

            context.insert(operation)
            context.delete(parking)

            try context.save()
            print("Parking deleted locally: \(id)")
        } catch {
            context.rollback()
            print("Error deleting parking: \(error)")
            throw error
        }
    }

    
    // save parkings received from the server locally
    func saveServerParkings(_ parkings: [ParkingDTO]) throws {
        do {
            let localParkings = try context.fetch(
                FetchDescriptor<ParkingSession>()
            )

            let operations = try context.fetch(
                FetchDescriptor<PendingOperation>()
            )
        
            for dto in parkings {
                guard let id = dto.id else {
                    continue   //verif if the parkings have id
                }

                // protect pending local changes
                if operations.contains(where: { $0.parkingId == id }) {
                    continue
                }

                if let parking = localParkings.first(where: { $0.id == id }) { //if the parking exists update

                    parking.name = dto.name
                    parking.address = dto.address
                    parking.latitude = dto.latitude
                    parking.longitude = dto.longitude
                    parking.parkingType = dto.parkingType
                    parking.startTime = dto.startTime
                    parking.endTime = dto.endTime
                    parking.notes = dto.notes

                } else {
                    context.insert(dto.toParkingSession()) //create
                }
            }

            try context.save()
            print("Server parkings saved locally")

        } catch {
            context.rollback()
            print("Error saving server parkings: \(error)")
            throw error
        }
    }

    // recover deletions missed while offline
    func reconcileServerParkings(_ parkings: [ParkingDTO]) throws {
        do {
            let localParkings = try context.fetch(
                FetchDescriptor<ParkingSession>()
            )

            let operations = try context.fetch(
                FetchDescriptor<PendingOperation>()
            )

            let serverIds = Set(parkings.compactMap { $0.id })
//extract unique ids from the server without duplicates or nil
            
            for parking in localParkings {
                ///pt fiecare parcare verif daca are op nesicr
                let hasPendingOperation = operations.contains {
                    $0.parkingId == parking.id
                }

                if !serverIds.contains(parking.id) && !hasPendingOperation {
                    context.delete(parking) //o stergem
                }
            }

            try context.save()
            print("Local and server parkings synchronized")

        } catch {
            context.rollback()
            print("Reconciliation error: \(error)")
            throw error
        }
    }

    // delete a parking (locally) removed from the server when WEBSOCKET notif
    func deleteServerParking(id: UUID) throws {
        do {
            let operations = try context.fetch(
                FetchDescriptor<PendingOperation>()
            )

            if operations.contains(where: { $0.parkingId == id }) {
                return
            }

            let parkings = try context.fetch(
                FetchDescriptor<ParkingSession>()
            )

            if let parking = parkings.first(where: { $0.id == id }) {
                context.delete(parking)
                try context.save()
                print("Server parking deleted locally: \(id)")
            }

        } catch {
            context.rollback()
            print("Error deleting server parking: \(error)")
            throw error
        }
    }

    // save an operation for later synchronization
    private func saveOperation(
        _ action: String,
        parking: ParkingSession
    ) throws {

        let dto = ParkingDTO(parking: parking)
        let data = try JSONEncoder().encode(dto)

        let operation = PendingOperation(
            action: action,
            parkingId: parking.id,
            payload: data
        )

        context.insert(operation)
    }
}


// read data using a separate model actor( previn epb de concurenta)
@ModelActor
actor ParkingReadRepository {

    func getAll() throws -> [ParkingSnapshot] {
        let descriptor = FetchDescriptor<ParkingSession>(
            sortBy: [
                SortDescriptor(\ParkingSession.startTime, order: .reverse)
            ]
        )

        do {
            let parkings = try modelContext.fetch(descriptor)

            return parkings.map { parking in
                ParkingSnapshot(
                    id: parking.id,
                    name: parking.name,
                    address: parking.address,
                    latitude: parking.latitude,
                    longitude: parking.longitude,
                    parkingType: parking.parkingType,
                    startTime: parking.startTime,
                    endTime: parking.endTime,
                    notes: parking.notes
                )
            }

        } catch {
            print("Error loading parkings: \(error)")
            throw error
        }
    }
}


// simple copy of a parking used by the viewmodel
struct ParkingSnapshot: Identifiable, Sendable {

    let id: UUID
    let name: String
    let address: String
    let latitude: Double
    let longitude: Double
    let parkingType: String
    let startTime: Date
    let endTime: Date?
    let notes: String?
}
