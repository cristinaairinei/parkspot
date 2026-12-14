import Foundation



class ParkingWebSocket {
    
    private var socket: URLSessionWebSocketTask? // stores the websocket connection
    private let url = ServerConfig.webSocketURL // websocket server address
    var onMessage: ((String) -> Void)? // callback for received messages

  
    func connect() {
        guard socket == nil else { return } // prevents multiple connections
        let serverURL = URL(string: url)! // converts the string into a url
        socket = URLSession.shared.webSocketTask(with: serverURL) // creates the websocket connection
        socket?.resume() // start the connection
        print("WebSocket connection started")
        receive() // starts listening for messages
    }

 
    private func receive() {
        socket?.receive { [weak self] result in // waits for a message from the server
            //permite accesarea obj in interiorul callback ului fara al mentine inutil in memorie
            switch result {
            case .success(let message): // a message was received successfully
                if case .string(let text) = message { // checks if the message contains text
                    print("WebSocket received: \(text)")
                    self?.onMessage?(text) //callback to viewmodel
                }
                self?.receive() // wait for the next message

            case .failure(let error):
                print("WebSocket error: \(error.localizedDescription)")
                self?.socket = nil // clears the connection reference
            }
        }
    }

   
    func disconnect() {
        socket?.cancel(with: .normalClosure, reason: nil) // closes the websocket connection
        socket = nil // clears the connection reference
        print("WebSocket disconnected")
    }
}
