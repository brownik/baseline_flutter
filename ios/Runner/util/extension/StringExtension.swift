import Foundation

extension String {
    func decodeFromString<T: Decodable>(_ type: T.Type) -> T? {
        guard let data = self.data(using: .utf8) else { return nil }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            print("디코딩 실패: \(error)")
            return nil
        }
    }
}
