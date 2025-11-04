import Foundation

struct ChannelSendData: Codable {
    let success: Bool
    var data: AnyCodable? = nil
    var error: String? = nil
}

extension ChannelSendData {
    func toJsonString() -> String? {
        do {
            let jsonData = try JSONEncoder().encode(self)
            return String(data: jsonData, encoding: .utf8)
        } catch {
            print("❌ ChannelSendData toJsonString 변환 실패: \(error)")
            return nil
        }
    }
}
