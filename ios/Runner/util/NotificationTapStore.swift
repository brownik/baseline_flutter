// 탭한 푸시 알림 데이터를 Dart가 가져갈 때까지 보관한다 (콜드 스타트는 Dart 준비 전에 탭이 들어오므로 pull 방식)
import Foundation

final class NotificationTapStore {
    static let shared = NotificationTapStore()

    private let lock = NSLock()
    private var pending: [String: String]?

    /// 가져가면 비운다
    func take() -> [String: String]? {
        lock.lock(); defer { lock.unlock() }
        let value = pending
        pending = nil
        return value
    }

    /// FCM 알림이면 data를 보관하고 true. 시스템 키(aps, gcm.*, google.*, fcm_options)는 제외한다.
    @discardableResult
    func save(userInfo: [AnyHashable: Any]) -> Bool {
        guard userInfo["gcm.message_id"] != nil else { return false }
        var data: [String: String] = [:]
        for (key, value) in userInfo {
            guard let key = key as? String else { continue }
            if key == "aps" || key == "fcm_options" || key.hasPrefix("gcm.") || key.hasPrefix("google.") {
                continue
            }
            data[key] = value as? String ?? String(describing: value)
        }
        lock.lock(); pending = data; lock.unlock()
        return true
    }
}
