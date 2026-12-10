import Foundation

struct LocationData: Codable {
    var lat: String
    var lng: String
}

struct OpenMapData: Codable {
    var lat: String
    var lng: String
    var socialType: String? = ""
}

struct OpenNaviData: Codable {
    var lat: String
    var lng: String
    var socialType: String? = ""
    var title: String? = ""
}
