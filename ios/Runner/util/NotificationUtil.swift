import UserNotifications
import UIKit

func showNotification(
    title: String,
    body: String,
    identifier: String = UUID().uuidString,
    timeInterval: TimeInterval = 1.0,
    userInfo: [AnyHashable: Any]? = nil
) {
    let content = UNMutableNotificationContent()
    content.title = title
    content.body = body
    content.badge = nil
    content.sound = .default
    if let userInfo = userInfo {
        content.userInfo = userInfo
    }
    
    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: false)
    
    let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
    
    UNUserNotificationCenter.current().add(request) { error in
        if let error = error {
            print("알림 등록 실패: \(error)")
        } else {
            print("알림 등록 성공")
        }
    }
}


