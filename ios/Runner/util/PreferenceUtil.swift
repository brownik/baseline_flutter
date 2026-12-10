import Foundation

class PreferencesUtil {
    static let shared = PreferencesUtil()
    
    private let defaults = UserDefaults.standard

    func get(_ key: String, defaultValue: Bool) -> Bool {
        return defaults.bool(forKey: key)
    }

    func get(_ key: String, defaultValue: String = "") -> String {
        return defaults.string(forKey: key) ?? defaultValue
    }

    func put(_ key: String, value: Bool) -> Bool {
        defaults.set(value, forKey: key)
        return get(key, defaultValue: !value) == value
    }

    func put(_ key: String, value: String) -> Bool {
        defaults.set(value, forKey: key)
        return get(key) == value
    }
    
    func remove(_ key: String) {
        defaults.removeObject(forKey: key)
    }
}
