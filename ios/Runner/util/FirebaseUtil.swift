// Firebase native util. 토큰/원격구성 채널 호출을 처리.
// 변경: race-safe 위해 인스턴스 channelListener 슬롯 제거. caller가 전달한 listener를 closure로 직접 사용.
// 변경: getToken 시 APNs token 미등록 상태이면 잠시 대기 후 재시도. 모든 분기에서 reply 보장.
import FirebaseCore
import FirebaseAnalytics
import FirebaseCrashlytics
import FirebaseRemoteConfig
import FirebaseMessaging

class FirebaseUtil: NSObject {
    static let shared = FirebaseUtil()

    private var crashlytics: Crashlytics!

    // APNs 등록 대기 정책. 0.5s × 6 = 최대 3s 대기 후에도 nil이면 그대로 token() 호출하고 결과 reply.
    private let apnsRetryInterval: TimeInterval = 0.5
    private let apnsMaxRetry: Int = 6

    func `init`() {
        FirebaseApp.configure()
        crashlytics = Crashlytics.crashlytics()
    }

    func getRemoteConfig<T: Codable>(
        key: String,
        type: T.Type,
        listener: ChannelListener,
    ) {
        let remoteConfig = RemoteConfig.remoteConfig()
        let settings = RemoteConfigSettings()
        settings.minimumFetchInterval = 0
        remoteConfig.configSettings = settings

        remoteConfig.fetchAndActivate { status, error in
            guard error == nil else {
                listener.onError(Messages.fetchRemoteConfigError)
                return
            }

            let value: T?

            switch type {
            case is Bool.Type:
                value = remoteConfig[key].boolValue as? T
            case is Int.Type:
                value = remoteConfig[key].numberValue.intValue as? T
            case is Double.Type:
                value = remoteConfig[key].numberValue.doubleValue as? T
            case is String.Type:
                value = remoteConfig[key].stringValue as? T
            case is Data.Type:
                value = remoteConfig[key].dataValue as? T
            default:
                let jsonString = remoteConfig[key].stringValue
                if !jsonString.isEmpty {
                    value = jsonString.decodeFromString(type)
                } else {
                    value = nil
                }
            }

            if let value = value {
                listener.onSuccess(value)
            } else {
                listener.onError(Messages.remoteConfigUnDefineError)
            }
        }
    }

    func setApnsToken(token: Data) {
        Messaging.messaging().apnsToken = token
    }

    func getToken(
        listener: ChannelListener,
    ) {
        getToken(listener: listener, retryCount: 0)
    }

    private func getToken(listener: ChannelListener, retryCount: Int) {
        // APNs token이 도착하기 전에 FCM token을 요청하면 token/error 모두 nil로 콜백되는 케이스가 있음.
        // 일정 횟수 안에서 대기 후 재시도.
        if Messaging.messaging().apnsToken == nil && retryCount < apnsMaxRetry {
            DispatchQueue.main.asyncAfter(deadline: .now() + apnsRetryInterval) { [weak self] in
                self?.getToken(listener: listener, retryCount: retryCount + 1)
            }
            return
        }

        Messaging.messaging().token { token, error in
            if let token = token {
                listener.onSuccess(MessagingTokenData(token: token))
                return
            }
            // error가 있든 nil-nil 케이스든 항상 onError로 reply 보장.
            _ = error
            listener.onError(Messages.fcmTokenError)
        }
    }
}
