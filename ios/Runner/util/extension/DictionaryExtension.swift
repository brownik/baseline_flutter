extension Dictionary {
    func decode<T: Decodable>(_ type: T.Type) -> T? {
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: self)
            return try JSONDecoder().decode(T.self, from: jsonData)
        } catch {
            print("❌ 디코딩 실패: \(error)")
            return nil
        }
    }
}
