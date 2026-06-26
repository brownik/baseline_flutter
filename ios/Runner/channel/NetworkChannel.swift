// Network native channel.
// EventChannel(register stream)과 BasicMessageChannel(unRegister 단발성)을 분리된 channel name으로 등록.
// 같은 name으로 두 채널을 등록하면 iOS binary messenger에서 codec 충돌 → NSRangeException 크래시 발생.
import Flutter
import Foundation

class NetworkChannel: BaseBasicMessageHandler {

    private static let streamChannelName = "NETWORK_CHANNEL_STREAM"

    private var eventChannel: FlutterEventChannel?
    private let streamHandler: NetworkChannelStreamHandler

    init(controller: FlutterViewController) {
        self.streamHandler = NetworkChannelStreamHandler()
        super.init(controller: controller, channelName: "NETWORK_CHANNEL")

        // BasicMessage 호출(unRegister)을 race-safe per-call reply capture로 처리.
        messageChannel?.setMessageHandler { [weak self] message, reply in
            self?.handleMessage(message: message, reply: reply)
        }

        // EventChannel(register stream)은 분리된 channel name으로 등록.
        eventChannel = FlutterEventChannel(
            name: Self.streamChannelName,
            binaryMessenger: controller.binaryMessenger
        )
        eventChannel?.setStreamHandler(streamHandler)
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
        case "unRegister":
            NetworkUtil.shared.stopNetworkMonitor()
            listener.onSuccess(nil)
        default:
            listener.onError(Messages.commonError)
        }
    }
}

private class NetworkChannelStreamHandler: BaseStreamHandler {

    override func setHandler() {
        handlers = [
            "register": { [weak self] _ in
                guard let self = self else { return }
                NetworkUtil.shared.startNetworkMonitor(listener: self)
            },
        ]
    }
}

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
