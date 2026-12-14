import SwiftUI
import SwiftData

@main
struct ParkSpotApp: App { //respects the protocol

    var body: some Scene {

        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [ 
            ParkingSession.self,
            PendingOperation.self //save the operations that haven t been sync with the server
        ]) // configure local database for both models
    }
}
