// 사용자가 탭한 푸시 알림의 FCM data (Dart getNotificationTap 응답)
import Foundation

struct NotificationTapData: Codable {
    var data: [String: String]?
}
