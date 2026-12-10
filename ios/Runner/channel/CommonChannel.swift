// Common native channel. 메시지 수신 시점의 reply를 closure로 capture하여 per-call listener로
// 전달. 권한 결과는 PermissionUtil이 비동기로 통보하므로 진행 중인 reply를 별도 슬롯에 보관.
import Flutter
import Foundation

class CommonChannel: BaseBasicMessageHandler, PermissionResultListener {

    // 권한 요청의 native 비동기 콜백 reply만 별도 보관.
    private var pendingPermissionReply: FlutterReply?

    init(messenger: FlutterBinaryMessenger) {
        super.init(messenger: messenger, channelName: "COMMON_CHANNEL")
        // base의 self.reply 슬롯 방식을 우회. 호출별 reply를 closure로 capture.
        messageChannel?.setMessageHandler { [weak self] message, reply in
            self?.handleMessage(message: message, reply: reply)
        }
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
        case "getPackageInfo":
            handleGetPackageInfo(listener: listener)
        case "requestPermission":
            handleRequestPermission(decoded: data, reply: reply)
        case "openSettings":
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
            listener.onSuccess(nil)
        case "openExternalLink":
            handleOpenExternalLink(data: data, listener: listener)
        case "putPreferences":
            handlePutPreferences(data: data, listener: listener)
        case "getPreferences":
            handleGetPreferences(data: data, listener: listener)
        // Google Play Zero-Tap Sign-In 복원(Restore Credentials)은 Android 전용
        case "createRestoreCredential", "getRestoreCredential", "clearRestoreCredential":
            listener.onSuccess(RestoreCredentialResultData(reason: "unsupported"))
        default:
            listener.onError(Messages.commonError)
        }
    }

    private func handleOpenExternalLink(data: ChannelReceiveData, listener: ChannelListener) {
        guard let linkData = data.decodeFromData(LinkData.self),
              let url = URL(string: linkData.url),
              UIApplication.shared.canOpenURL(url) else {
            listener.onError(Messages.commonError)
            return
        }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
        listener.onSuccess(nil)
    }

    private func handlePutPreferences(data: ChannelReceiveData, listener: ChannelListener) {
        guard let prefData = data.decodeFromData(PreferencesData.self) else {
            listener.onError(Messages.commonError)
            return
        }
        let result = PreferencesUtil.shared.put(prefData.key, value: prefData.value?.value as? String ?? "")
        if result {
            listener.onSuccess(nil)
        } else {
            listener.onError(Messages.commonError)
        }
    }

    private func handleGetPreferences(data: ChannelReceiveData, listener: ChannelListener) {
        guard let prefData = data.decodeFromData(PreferencesData.self) else {
            listener.onError(Messages.commonError)
            return
        }
        let value = PreferencesUtil.shared.get(
            prefData.key,
            defaultValue: prefData.defaultValue?.value as? String ?? ""
        ).replacingOccurrences(of: "\"", with: "")

        listener.onSuccess(
            PreferencesData(
                key: prefData.key,
                value: AnyCodable(value)
            )
        )
    }

    private func handleGetPackageInfo(listener: ChannelListener) {
        let main = Bundle.main
        listener.onSuccess(
            PackageInfoData(
                packageName: main.bundleIdentifier ?? "",
                versionName: main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "",
                versionCode: main.infoDictionary?["CFBundleVersion"] as? String ?? ""
            )
        )
    }

    private func handleRequestPermission(decoded: ChannelReceiveData, reply: @escaping FlutterReply) {
        guard let permissionData = decoded.decodeFromData(RequestPermissionData.self) else {
            sendReplyTo(reply: reply, success: false, error: Messages.commonError)
            return
        }
        pendingPermissionReply = reply
        PermissionUtil.shared.checkPermission(permissionNames: permissionData.permissionNames, listener: self)
    }

    func onPermissionGranted() {
        replyPermission(data: ResultPermissionData(granted: true))
    }

    func onPermissionDenied(_ deniedList: [String]) {
        replyPermission(data: ResultPermissionData(granted: false, deniedList: deniedList))
    }

    private func replyPermission(data: Codable) {
        guard let reply = pendingPermissionReply else { return }
        pendingPermissionReply = nil
        sendReplyTo(reply: reply, success: true, data: data, error: nil)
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
