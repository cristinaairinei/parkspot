import Foundation

class ParkingAPI { // handles rest communication with the server (how we send data)

    private let baseURL = ServerConfig.baseURL
    private let encoder = JSONEncoder() // converts objects into json
    private let decoder = JSONDecoder()

    init() {
        encoder.dateEncodingStrategy = .iso8601 // standard format for sending & receiving dates
        decoder.dateDecodingStrategy = .iso8601
    }


    func getAll() async throws -> [ParkingDTO] { // returns all parkings from the server
        let url = URL(string: baseURL)! // converts the string into a url
        let (data, response) = try await URLSession.shared.data(from: url) // sends a get request and waits for the response

        try checkResponse(data, response) // checks if the request was successful
        return try decoder.decode([ParkingDTO].self, from: data) // converts json into a list of parking dtos
    }

  
    func add(_ parking: ParkingDTO) async throws -> ParkingDTO {
        let url = URL(string: baseURL)!
        var request = URLRequest(url: url) // creates a configurable http request & sets the http method to post
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type") // tells the server that the body contains json

        
        var newParking = parking // creates a copy of the parking dto
        newParking.id = nil // server generates the id so we delete the local id
        request.httpBody = try encoder.encode(newParking) // converts the parking into json and adds it to the request body

        
        let (data, response) = try await URLSession.shared.data(for: request)
        try checkResponse(data, response) // checks if the creation was successful
        return try decoder.decode(ParkingDTO.self, from: data) //the dto from the server
    }

 
    
    func update(_ id: UUID, _ parking: ParkingDTO) async throws -> ParkingDTO {

        let url = URL(string: "\(baseURL)/\(id.uuidString.lowercased())")! // adds the parking id to the url using lowercase letters
        var request = URLRequest(url: url) // creates the http request with put method
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        
        request.httpBody = try encoder.encode(parking) // converts the updated parking into json
        let (data, response) = try await URLSession.shared.data(for: request)
        try checkResponse(data, response)
        return try decoder.decode(ParkingDTO.self, from: data)
    }

    
    
  
    func delete(_ id: UUID) async throws {
        
        let url = URL(string: "\(baseURL)/\(id.uuidString.lowercased())")! // adds the parking id to the url
        var request = URLRequest(url: url) // creates the http request
        request.httpMethod = "DELETE"

        let (data, response) = try await URLSession.shared.data(for: request) // sends the delete request without a body
        try checkResponse(data, response) // checks if the deletion was successful
    }

    
    
    

    func isServerAvailable() async -> Bool { //online & offline functionality
        do {
            let url = URL(string: ServerConfig.healthURL)! // creates the health endpoint url
            var request = URLRequest(url: url) // creates a get request
            request.timeoutInterval = 3

            let (_, response) = try await URLSession.shared.data(for: request) // sends the request and ignores the response body
            return (response as? HTTPURLResponse)?.statusCode == 200

        } catch {
            print("Server unavailable: \(error)")
            return false
        }
    }

    
    
  
    private func checkResponse(_ data: Data, _ response: URLResponse) throws { // validates the response received from the server
        
        guard let httpResponse = response as? HTTPURLResponse else { // checks if the response is a valid http
            throw APIError(message: "Invalid server response")
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            
            let error = try? decoder.decode(APIError.self, from: data)
            throw error ?? APIError(message: "Server operation failed")
        }
    }
}
    //try? return nil if an error occurs


struct APIError: LocalizedError, Decodable { // represents an error that can be decoded from json
    let message: String
    var errorDescription: String? {
        return message
    }
}
