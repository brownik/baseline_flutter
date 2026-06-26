import Flutter
import Foundation

class BaseBasicMessageHandler: ChannelListener {
    
    init(
        controller: FlutterViewController,
        channelName: String
    ) {
        messageChannel = FlutterBasicMessageChannel(
            name: channelName,
            binaryMessenger: controller.binaryMessenger,
            codec: FlutterStringCodec.sharedInstance()
        )
        
        setHandler()
        
        setupMessageHandler()
    }
    
    var messageChannel: FlutterBasicMessageChannel?
    
    var reply: FlutterReply? = nil
    
    var handlers: [String: (ChannelReceiveData) throws -> Void] = [:]
    
    func setHandler() {
        fatalError("BaseBasicMessageHandler.setHandler() must be overridden by subclass.")
    }
    
    private func setupMessageHandler() {
        messageChannel?.setMessageHandler { message, reply in
            self.reply = reply
            
            guard let messageString = message as? String,
                  let data = messageString.decodeFromString(ChannelReceiveData.self) else {
                self.onError()
                return
            }
            
            guard let handler = self.handlers[data.key] else {
                self.onError()
                return
            }
            
            do {
                try handler(data)
            } catch {
                self.onError()
            }
        }
    }
    
    
    func onSuccess(_ data: Codable? = nil) {
        sendReply(success: true, data: data)
    }
    
    func onError(_ error: Messages? = Messages.commonError) {
        sendReply(success: false, error: error)
    }
    
    func sendMessage(message: String?) {
        messageChannel?.sendMessage(message) { reply in }
    }

    private func sendReply(
        success: Bool,
        data: Codable? = nil,
        error: Messages? = nil
    ) {
        sendReplyTo(reply: self.reply, success: success, data: data, error: error)
    }

    // race-safe reply 헬퍼. self.reply 슬롯이 덮어써져도 호출 시점에 capture된 reply로 응답 가능.
    // FlutterReply는 반드시 main thread에서 호출되어야 하므로 dispatch 보장.
    // (PermissionUtil 등 background Task에서 listener.onSuccess가 호출되어 응답이 누락되던 문제 차단)
    func sendReplyTo(
        reply: FlutterReply?,
        success: Bool,
        data: Codable? = nil,
        error: Messages? = nil
    ) {
        let payload = ChannelSendData(
            success: success,
            data: data?.toAnyCodable(),
            error: error?.value
        ).toJsonString()

        if Thread.isMainThread {
            reply?(payload)
        } else {
            DispatchQueue.main.async {
                reply?(payload)
            }
        }
    }
}
