import Foundation
import SwiftData
import Observation


@MainActor
@Observable//observa schimbarile produse si actualiz ui ul
class ParkingViewModel {

    var parkingSessions: [ParkingSnapshot] = [] // parking sessions stored in memory
    var loadError: String?
    var isOffline = false
    private var hasLoaded = false
    private var isLoading = false
    private let api = ParkingAPI()
    private let webSocket = ParkingWebSocket()
    private let connectionMonitor = ConnectionMonitor()
    private var syncManager: SyncManager? //we need model context first
    private var pendingServerEvents: [String] = [] //// store mes received during synchronization

    // load parkings when the application starts (1 time)
    func loadParkings(container: ModelContainer) async {
        guard !hasLoaded && !isLoading else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            let repository = ParkingRepository(
                context: container.mainContext
            )

            do {
                let serverParkings = try await api.getAll() //get from server
                try repository.saveServerParkings(serverParkings)
                isOffline = false
                print("Parkings retrieved from server")

            } catch let error as URLError {
                isOffline = true
                print("Server connection error: \(error)")

            } catch {
                loadError = "Could not retrieve data from the server."
                print("Server error: \(error)")
            }

            let reader = ParkingReadRepository(
                modelContainer: container
            )
            parkingSessions = try await reader.getAll()
            hasLoaded = true //we read the  local data

        } catch {
            loadError = "Could not load saved parkings."
            print("Error loading parkings: \(error)")
        }
    }

    //nu trb sa citim de pe server dupa fiecare operatie
    // add a parking to the memory list displayed
    func parkingAdded(_ parking: ParkingSession) {
        parkingSessions.append(makeSnapshot(parking))
        sortParkings()
    }

    
    func parkingUpdated(_ parking: ParkingSession) {
        if let index = parkingSessions.firstIndex(
            where: { $0.id == parking.id }
        ) {
            parkingSessions[index] = makeSnapshot(parking)
        }
        sortParkings()
    }

    func parkingDeleted(id: UUID) {
        parkingSessions.removeAll { $0.id == id }
    }
    

    // connect to the websocket
    func connectWebSocket(context: ModelContext) {
        webSocket.onMessage = { [weak self] message in
            //evita pastrarea inutila in memorie
            Task { @MainActor in
                self?.handleServerEvent(message,context: context)
            }
        }
        webSocket.connect()
    }

    // process the message received from the server
    private func handleServerEvent(_ message:String,context:ModelContext)
    {

        // wait until synchronization finishes
        if syncManager?.isSyncing == true {
            pendingServerEvents.append(message)
            return
        }

        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601

            let event = try decoder.decode(
                ParkingEvent.self,
                from: Data(message.utf8)
            ) //decodif mesajul

            // protect unsynchronized local changes
            let repository = ParkingRepository(context: context)
            let operations = try context.fetch(
                FetchDescriptor<PendingOperation>()
            )
            if operations.contains(where: {
                $0.parkingId == event.parkingId
            }) {
                return
            }

            
            switch event.action {

            case "CREATE", "UPDATE":

                if let parking = event.parking {

                    try repository.saveServerParkings([parking])

                    let snapshot = makeSnapshot(
                        parking.toParkingSession()
                    )

                    parkingSessions.removeAll {
                        $0.id == snapshot.id //remove the old snapshot from the memory list
                    }

                    parkingSessions.append(snapshot)
                    sortParkings()
                }

            case "DELETE":
                if let id = event.parkingId {
                    try repository.deleteServerParking(id: id)
                    parkingDeleted(id: id)
                }

            default:
                print("Unknown server event")
                return
            }

            print("Server event processed: \(event.action)")

        } catch {
            loadError = "Could not apply server changes."
            print("WebSocket event error: \(error)")
        }
    }

    // monitor the server connection
    func startMonitoring(context: ModelContext) {
        connectionMonitor.start { [weak self] in
            await self?.checkConnection(context: context)
        }
    }//o va apela la 5 sec
    

    // check the server connection
    private func checkConnection(context: ModelContext) async {
        let isAvailable = await api.isServerAvailable()
        if isAvailable {
            // avoid starting another synchronization
            if syncManager?.isSyncing == true {
                return
            }
            let wasOffline = isOffline//past
            isOffline = false //current
            await synchronize(context: context) //sync local changes
            if isOffline {
                return
            }

            connectWebSocket(context: context)
            // recover changes missed while offline
            if wasOffline {
                do {
                    let serverParkings = try await api.getAll()
                    let repository = ParkingRepository(
                        context: context
                    )

                    try repository.saveServerParkings(serverParkings)

                    try repository.reconcileServerParkings(serverParkings)

                    let reader = ParkingReadRepository(
                        modelContainer: context.container
                    )

                    parkingSessions = try await reader.getAll()
                    print("Server data recovered")

                } catch {
                    isOffline = true
                    print("Reconnection error: \(error)")
                }
            }

        } else {
            isOffline = true
            webSocket.disconnect()
        }
    }

    // synchronize local operations with the server
    func synchronize(context: ModelContext) async {
        if syncManager == nil {
            syncManager = SyncManager(context: context)
            syncManager?.onIdChanged = { [weak self] oldId, newId in
                self?.replaceParkingId(oldId, with: newId)
            }
        }
        guard syncManager?.isSyncing == false else {
            return
        }
        do {
            try await syncManager?.synchronize()
            print("Pending operations synchronized")

        } catch let error as URLError {
            isOffline = true
            print("Connection error: \(error)")

        } catch {
            loadError = "Could not synchronize parking data."
            print("Synchronization error: \(error)")
        }

        // process events received during synchronization
        let events = pendingServerEvents
        pendingServerEvents.removeAll()
        for message in events {
            handleServerEvent(message, context: context)
        }
    }

    // replace the temporary id in the displayed list
    private func replaceParkingId(
        _ oldId: UUID,
        with newId: UUID
    ) {

        if let parking = parkingSessions.first(
            where: { $0.id == oldId }
        ) {

            parkingSessions.removeAll {
                $0.id == oldId || $0.id == newId
            }

            parkingSessions.append(
                ParkingSnapshot(
                    id: newId,
                    name: parking.name,
                    address: parking.address,
                    latitude: parking.latitude,
                    longitude: parking.longitude,
                    parkingType: parking.parkingType,
                    startTime: parking.startTime,
                    endTime: parking.endTime,
                    notes: parking.notes
                )
            )

            sortParkings()
        }
    }

    // convert a parking into a snapshot
    private func makeSnapshot(
        _ parking: ParkingSession
    ) -> ParkingSnapshot {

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

    // display the newest parkings first
    private func sortParkings() {

        parkingSessions.sort {
            $0.startTime > $1.startTime
        }
    }
}
