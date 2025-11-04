func toStringDictionary<T: Encodable>(_ model: T) -> [String: String?]? {
    guard let data = try? JSONEncoder().encode(model),
          let dictionary = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: String?] else {
        return nil
    }
    return dictionary
}
