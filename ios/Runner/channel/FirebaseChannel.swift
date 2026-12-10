// Firebase native channel. reply 슬롯이 동시 호출에 덮어써지는 race를 막기 위해
// 메시지 수신 시점의 reply를 closure로 capture하여 per-call listener에 전달.
import Flutter
import Foundation

class FirebaseChannel: BaseBasicMessageHandler {

    init(messenger: FlutterBinaryMessenger) {
        super.init(messenger: messenger, channelName: "FIREBASE_CHANNEL")
        // base의 setupMessageHandler는 self.reply 슬롯 방식이라 race 위험.
        // 같은 messageChannel에 새 handler를 등록해 덮어쓰기. 호출별 reply를 closure로 capture.
        messageChannel?.setMessageHandler { [weak self] message, reply in
            self?.handleMessage(message: message, reply: reply)
        }
    }

    /// 앱 실행 중 알림 탭을 Dart에 알린다. Dart는 getNotificationTap으로 데이터를 가져간다.
    func notifyNotificationTap() {
        sendMessage(message: "notificationTap")
    }

    override func setHandler() {
        // base가 init에서 호출하지만, 본 채널은 자체 messageHandler를 사용하므로 no-op.
    }

    private func handleMessage(message: Any?, reply: @escaping FlutterReply) {
        guard let messageString = message as? String,
              let data = messageString.decodeFromString(ChannelReceiveData.self) else {
            sendReplyTo(reply: reply, success: false, error: Messages.commonError)
            return
        }

        let listener = _PerCallChannelListener(reply: reply, parent: self)

        switch data.key {
        case "getToken":
            FirebaseUtil.shared.getToken(listener: listener)
        case "getRemoteConfig":
            handleGetRemoteConfig(decoded: data, listener: listener)
        case "getNotificationTap":
            listener.onSuccess(NotificationTapData(data: NotificationTapStore.shared.take()))
        default:
            listener.onError(Messages.commonError)
        }
    }

    private func handleGetRemoteConfig(decoded: ChannelReceiveData, listener: ChannelListener) {
        guard let remoteConfigData = decoded.decodeFromData(RemoteConfigData.self) else {
            listener.onError(Messages.commonError)
            return
        }

        switch remoteConfigData.key {
        case "insideNetwork":
            FirebaseUtil.shared.getRemoteConfig(
                key: remoteConfigData.key,
                type: InsideNetworkData.self,
                listener: listener
            )
        case "serverList":
            FirebaseUtil.shared.getRemoteConfig(
                key: remoteConfigData.key,
                type: ServerListData.self,
                listener: listener
            )
        default:
            listener.onError(Messages.commonError)
        }
    }
}

// 호출별 reply를 capture하여 race 없이 응답하는 listener.
private final class _PerCallChannelListener: ChannelListener {
    private let reply: FlutterReply
    private weak var parent: BaseBasicMessageHandler?

    init(reply: @escaping FlutterReply, parent: BaseBasicMessageHandler) {
        self.reply = reply
        self.parent = parent
    }

    func onSuccess(_ data: Codable?) {
        parent?.sendReplyTo(reply: reply, success: true, data: data, error: nil)
    }

    func onError(_ error: Messages?) {
        parent?.sendReplyTo(reply: reply, success: false, data: nil, error: error)
    }
}
