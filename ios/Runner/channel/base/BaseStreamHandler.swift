import Flutter
import Foundation

class BaseStreamHandler: NSObject, FlutterStreamHandler, ChannelListener {

    var eventSink: FlutterEventSink?

    var handlers: [String: (ChannelReceiveData) throws -> Void] = [:]

    // handlers는 한 번만 등록. 매 onListen마다 재할당하지 않는다.
    private var handlersConfigured = false

    func setHandler() {
        fatalError("BaseStreamHandler.setHandler() must be overridden by subclass.")
    }

    func onListen(withArguments arguments: Any?, eventSink: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = eventSink

        if !handlersConfigured {
            setHandler()
            handlersConfigured = true
        }

        guard let messageString = arguments as? String,
              let data = messageString.decodeFromString(ChannelReceiveData.self) else {
            onError(Messages.commonError)
            return nil
        }

        guard let handler = self.handlers[data.key] else {
            self.onError(Messages.commonError)
            return nil
        }

        do {
            try handler(data)
        } catch {
            self.onError(Messages.commonError)
            return nil
        }

        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        // sink가 cancel되면 비동기 emit이 stale sink를 사용하지 않도록 nil 처리.
        eventSink = nil
        return nil
    }
    
    func onSuccess(_ data: Codable?) {
        sendEvent(success: true, data: data)
    }
    
    func onError(_ error: Messages?) {
        sendEvent(success: false, error: error)
    }
    
    private func sendEvent(
        success: Bool,
        data: Codable? = nil,
        error: Messages? = nil
    ) {
        DispatchQueue.main.async {
            self.eventSink?(
                ChannelSendData(
                    success: success,
                    data: data?.toAnyCodable(),
                    error: error?.value
                ).toJsonString()
            )
        }
    }
}
