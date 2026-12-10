import Flutter
import Foundation

class BaseEventChannel {
    
    init(
        messenger: FlutterBinaryMessenger,
        streamHandler: BaseStreamHandler,
        channelName: String
    ) {
        eventChannel = FlutterEventChannel(
            name: channelName,
            binaryMessenger: messenger
        )
        
        eventChannel?.setStreamHandler(streamHandler)
    }
    
    var eventChannel: FlutterEventChannel?
}
