import Flutter
import Foundation

class FileChannel: BaseEventChannel {
    
    init(messenger: FlutterBinaryMessenger) {
        super.init(messenger: messenger, streamHandler: FileChannelStreamHandler(), channelName: "FILE_CHANNEL")
    }
}

private class FileChannelStreamHandler: BaseStreamHandler {
    
    override func setHandler() {
        handlers = [
            "fileDownload": { try self.handleFileDownload(decoded: $0) },
        ]
    }
    
    private func handleFileDownload(decoded: ChannelReceiveData) throws {
        guard let downloadData = decoded.decodeFromData(RequestDownloadData.self) else {
            onError(Messages.commonError)
            return
        }
        
        DownloadUtil.shared.fileDownload(
            fileUrl: downloadData.fileUrl,
            fileName: downloadData.fileName,
            listener: self
        )
    }
}
