import Foundation

extension Encodable {
    func toAnyCodable() -> AnyCodable? {
        do {
            let jsonData = try JSONEncoder().encode(self)
            let jsonObject = try JSONSerialization.jsonObject(with: jsonData, options: [])
            return AnyCodable(jsonObject)
        } catch {
            print("⚠️ AnyCodable 변환 실패: \(error)")
            return nil
        }
    }
}
