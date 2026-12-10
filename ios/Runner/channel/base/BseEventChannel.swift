import Flutter
import Foundation

class BaseEventChannel {
    
    init(
        controller: FlutterViewController,
        streamHandler: BaseStreamHandler,
        channelName: String
    ) {
        eventChannel = FlutterEventChannel(
            name: channelName,
            binaryMessenger: controller.binaryMessenger
        )
        
        eventChannel?.setStreamHandler(streamHandler)
    }
    
    var eventChannel: FlutterEventChannel?
}
