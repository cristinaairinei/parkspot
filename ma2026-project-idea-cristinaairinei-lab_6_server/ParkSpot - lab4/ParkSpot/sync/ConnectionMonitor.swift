import Foundation

// periodically checks the server connection
@MainActor // apeleaza functii din view model

class ConnectionMonitor {
    private var monitoringTask: Task<Void, Never>? // optional asynchronous task that returns nothing and does not give errors.

    // start monitoring the server connection
    func start(onCheck: @escaping @MainActor () async -> Void) { // receives an asynchronous callback from viewmodel that can be executed even after start finishes
        
        guard monitoringTask == nil else { return } // prevents starting another task if monitoring is already running
        
        monitoringTask = Task {
            while !Task.isCancelled {
                await onCheck() // calls the viewmodel function and waits  for the connection check
            
                do { //waits 5 sec between checks
                    try await Task.sleep(for: .seconds(5)) // suspends the task for 5 seconds without blocking the main thread
                } catch {
                    break
                }
            }
        }
    }

    // stop monitoring the server connection
    func stop() {
        monitoringTask?.cancel() 
        monitoringTask = nil     }
}
