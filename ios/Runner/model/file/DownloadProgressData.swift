import Foundation

struct DownloadProgressData: Codable {
    var isComplete: Bool = false
    var progress: Int? = nil
}
