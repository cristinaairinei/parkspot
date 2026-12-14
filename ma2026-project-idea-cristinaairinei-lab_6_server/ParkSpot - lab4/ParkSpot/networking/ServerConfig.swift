
import Foundation

struct ServerConfig { //definirea adreselor (where we send the data)

  //static: apartine instantei, nu obj -> access : ServerConfig.host
    static let host = "192.168.1.128" //mac ip address of the server
    static let port = 8080 //server port
    static let baseURL = "http://\(host):\(port)/parkings" //for crud
    static let webSocketURL = "ws://\(host):\(port)/ws/parkings" //java endpoint
    static let healthURL = "http://\(host):\(port)/health"
}
