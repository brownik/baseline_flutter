// 웹에서 요청된 파일을 다운로드하고 사용자에게 공유 시트로 저장 위치 선택권 제공.
// 기존 .documentDirectory에만 저장하던 방식은 사용자가 파일을 찾기 어려운 UX 문제가 있었음.
import Foundation
import UIKit

class DownloadUtil: NSObject {
    static let shared = DownloadUtil()

    private var channelListener: ChannelListener? = nil

    private func getIendtifier() -> String {
        return UUID().uuidString
    }

    func fileDownload(
        fileUrl: String,
        fileName: String,
        listener: ChannelListener
    ) {
        self.channelListener = listener
        let identifier = getIendtifier()
        guard let url = URL(string: fileUrl) else {
            self.channelListener?.onError(Messages.checkUrlInfoError)
            return
        }

        let task = URLSession.shared.downloadTask(with: url) { [weak self] location, response, error in
            guard let self = self else { return }
            guard let location = location, error == nil else {
                showNotification(
                    title: Messages.downloadFail.value,
                    body: fileName,
                    identifier: identifier
                )
                self.channelListener?.onError(Messages.downloadTryError)
                return
            }

            let fileManager = FileManager.default
            let downloadsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
            let initialURL = downloadsDirectory.appendingPathComponent(fileName)
            let destinationURL = self.getAvailableFileName(for: initialURL)

            do {
                try fileManager.moveItem(at: location, to: destinationURL)

                showNotification(
                    title: Messages.downloadComplete.value,
                    body: destinationURL.lastPathComponent,
                    identifier: identifier,
                    userInfo: ["filePath": destinationURL.path]
                )
                self.channelListener?.onSuccess(DownloadProgressData(isComplete: true))

                // 다운로드 직후 공유 시트를 띄워 사용자가 "파일에 저장"/"클라우드"/"공유" 선택 가능.
                DispatchQueue.main.async {
                    self.presentShareSheet(fileUrl: destinationURL)
                }
            } catch {
                showNotification(
                    title: Messages.downloadFail.value,
                    body: destinationURL.lastPathComponent,
                    identifier: identifier
                )
                self.channelListener?.onError(Messages.downloadFail)
            }
        }

        task.resume()
    }

    private func presentShareSheet(fileUrl: URL) {
        guard FileManager.default.fileExists(atPath: fileUrl.path),
              let topController = getTopViewController() else {
            return
        }
        let activityVC = UIActivityViewController(
            activityItems: [fileUrl],
            applicationActivities: nil
        )
        // iPad 대응.
        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = topController.view
            popover.sourceRect = CGRect(
                x: topController.view.bounds.midX,
                y: topController.view.bounds.midY,
                width: 0,
                height: 0
            )
            popover.permittedArrowDirections = []
        }
        topController.present(activityVC, animated: true, completion: nil)
    }

    private func getAvailableFileName(for originalURL: URL) -> URL {
        let fileManager = FileManager.default
        var uniqueURL = originalURL
        var counter = 1

        while fileManager.fileExists(atPath: uniqueURL.path) {
            let fileExtension = originalURL.pathExtension
            let originalFileName = originalURL.deletingPathExtension().lastPathComponent
            let pattern = "\\(\\d+\\)$"
            let regex = try! NSRegularExpression(pattern: pattern)
            let range = NSRange(location: 0, length: originalFileName.utf16.count)
            let fileName = regex.stringByReplacingMatches(
                in: originalFileName,
                options: [],
                range: range,
                withTemplate: ""
            )

            let newFileName = "\(fileName)(\(counter))"
            uniqueURL = originalURL.deletingLastPathComponent()
                .appendingPathComponent(newFileName)
                .appendingPathExtension(fileExtension)
            counter += 1
        }

        return uniqueURL
    }
}
