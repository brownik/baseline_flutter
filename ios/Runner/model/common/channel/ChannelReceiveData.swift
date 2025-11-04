import Foundation

struct ChannelReceiveData: Decodable {
    let key: String
    let data: AnyCodable?
}

extension ChannelReceiveData {
    func decodeFromData<T: Decodable>(_ type: T.Type) -> T? {
        do {
            let dict = data?.value as? [String: Any]
            guard let dict else { return nil }
            let jsonData = try JSONSerialization.data(withJSONObject: dict)
            return try JSONDecoder().decode(T.self, from: jsonData)
        } catch {
            print("❌ 디코딩 실패: \(error)")
            return nil
        }
    }
}
