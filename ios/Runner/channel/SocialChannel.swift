// Social native channel. 메시지 수신 시점의 reply를 closure로 capture하여 per-call listener로 전달.
// 모든 분기에 default → onError 보장으로 reply 누락 차단.
import Flutter
import Foundation
import MapKit
import KakaoSDKNavi

class SocialChannel: BaseBasicMessageHandler {

    init(controller: FlutterViewController) {
        super.init(controller: controller, channelName: "SOCIAL_CHANNEL")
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
        case "signIn": handleSignIn(decoded: data, listener: listener)
        case "signOut": handleSignOut(decoded: data, listener: listener)
        case "shareSns": handleSnsShare(decoded: data, listener: listener)
        case "openMap": handleOpenMap(decoded: data, listener: listener)
        case "openNavi": handleOpenNavi(decoded: data, listener: listener)
        default: listener.onError(Messages.commonError)
        }
    }

    private func handleSignIn(decoded: ChannelReceiveData, listener: ChannelListener) {
        guard let type = decoded.decodeFromData(SocialTypeData.self) else {
            listener.onError(Messages.commonError)
            return
        }

        switch type.type {
        case "N": NaverUtil.shared.signIn(listener: listener)
        case "K": KakaoUtil.shared.signIn(listener: listener)
        case "A": AppleUtil.shared.signIn(listener: listener)
        default: listener.onError(Messages.commonError)
        }
    }

    private func handleSignOut(decoded: ChannelReceiveData, listener: ChannelListener) {
        guard let type = decoded.decodeFromData(SocialTypeData.self) else {
            listener.onError(Messages.commonError)
            return
        }

        switch type.type {
        case "N":
            NaverUtil.shared.signOut()
            listener.onSuccess(nil)
        case "K":
            KakaoUtil.shared.signOut()
            listener.onSuccess(nil)
        case "A":
            AppleUtil.shared.signOut()
            listener.onSuccess(nil)
        default:
            listener.onError(Messages.commonError)
        }
    }

    private func handleSnsShare(decoded: ChannelReceiveData, listener: ChannelListener) {
        guard let shareData = decoded.decodeFromData(SnsShareData.self) else {
            listener.onError(Messages.commonError)
            return
        }

        guard let detailData = shareData.data.toJsonObject() as? [String: Any] else {
            listener.onError(Messages.commonError)
            return
        }

        switch shareData.socialType {
        case "K":
            guard let kakaoData = detailData.decode(KakaoShareTemplateData.self) else {
                listener.onError(Messages.commonError)
                return
            }
            KakaoUtil.shared.share(templateData: kakaoData, listener: listener)
        case "S":
            guard let smsData = detailData.decode(SmsShareData.self) else {
                listener.onError(Messages.commonError)
                return
            }
            SmsUtil.shared.share(smsData: smsData, listener: listener)
        default:
            listener.onError(Messages.commonError)
        }
    }

    private func handleOpenMap(decoded: ChannelReceiveData, listener: ChannelListener) {
        guard let locationData = decoded.decodeFromData(OpenMapData.self) else {
            listener.onError(Messages.commonError)
            return
        }

        switch locationData.socialType {
        case "K":
            let kakaoMapUrl = "kakaoMap://look?p=\(locationData.lat),\(locationData.lng)"
            let appUrl = URL(string: kakaoMapUrl)!
            let appStoreUrl = URL(string: "itms-apps://itunes.apple.com/app/id304608425")!
            if UIApplication.shared.canOpenURL(appUrl) {
                UIApplication.shared.open(appUrl, options: [:], completionHandler: nil)
            } else {
                UIApplication.shared.open(appStoreUrl, options: [:], completionHandler: nil)
            }
            listener.onSuccess(nil)
        case "A":
            if let lat = Double(locationData.lat),
               let lng = Double(locationData.lng) {
                let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lng)
                let placemark = MKPlacemark(coordinate: coordinate, addressDictionary: nil)
                let mapItem = MKMapItem(placemark: placemark)
                mapItem.name = ""

                let launchOptions = [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving]
                mapItem.openInMaps(launchOptions: launchOptions)
                listener.onSuccess(nil)
            } else {
                listener.onError(Messages.commonError)
            }
        default:
            listener.onError(Messages.commonError)
        }
    }

    private func handleOpenNavi(decoded: ChannelReceiveData, listener: ChannelListener) {
        guard let openNaviData = decoded.decodeFromData(OpenNaviData.self) else {
            listener.onError(Messages.commonError)
            return
        }

        switch openNaviData.socialType {
        case "K":
            let destination = NaviLocation(
                name: openNaviData.title?.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "",
                x: openNaviData.lng,
                y: openNaviData.lat
            )
            let option = NaviOption(coordType: .WGS84)

            guard let url = NaviApi.shared.navigateUrl(destination: destination, option: option) else {
                listener.onError(Messages.commonError)
                return
            }

            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            } else {
                UIApplication.shared.open(NaviApi.webNaviInstallUrl, options: [:], completionHandler: nil)
            }
            listener.onSuccess(nil)
        case "A":
            if let lat = Double(openNaviData.lat),
               let lng = Double(openNaviData.lng) {
                let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lng)
                let placemark = MKPlacemark(coordinate: coordinate, addressDictionary: nil)
                let mapItem = MKMapItem(placemark: placemark)
                mapItem.name = openNaviData.title ?? ""

                let launchOptions = [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving]
                mapItem.openInMaps(launchOptions: launchOptions)
                listener.onSuccess(nil)
            } else {
                listener.onError(Messages.commonError)
            }
        default:
            listener.onError(Messages.commonError)
        }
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
