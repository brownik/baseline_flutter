// Restore Credentials 응답 모델 (Android 전용 기능이라 iOS는 unsupported로 응답)
import Foundation

struct RestoreCredentialResultData: Codable {
    var responseJson: String? = nil
    var reason: String? = nil
    var message: String? = nil
}
