import KakaoSDKAuth
import KakaoSDKUser
import KakaoSDKShare
import KakaoSDKTemplate
import KakaoSDKCommon

class KakaoUtil: NSObject {
    static let shared = KakaoUtil()
    
    private var channelListener: ChannelListener? = nil
    
    // 프로젝트별 값은 Info.plist의 KAKAO_APP_KEY에서만 관리한다.
    private let appKey: String = Bundle.main.object(forInfoDictionaryKey: "KAKAO_APP_KEY") as? String ?? ""
    
    func `init`() {
        KakaoSDK.initSDK(appKey: self.appKey)
    }
    
    func signIn(
        listener: ChannelListener
    ) {
        self.channelListener = listener
        let completion : (OAuthToken?, Error?) -> Void = { token, error in
            if token != nil {
                self.getMe(token!)
            }
            
            if let error = error {
                self.handleError(error)
            }
        }
        if (UserApi.isKakaoTalkLoginAvailable()) {
            UserApi.shared.loginWithKakaoTalk { (token, error) in
                if token != nil {
                    self.getMe(token!)
                }
                
                if let error = error {
                    // 사용자가 카카오톡에서 직접 취소한 경우는 계정 로그인으로 넘기지 않는다 (카카오 공식 가이드)
                    if case SdkError.ClientFailed(reason: .Cancelled, _) = error {
                        self.handleError(error)
                    } else {
                        UserApi.shared.loginWithKakaoAccount(completion: completion)
                    }
                }
            }
        } else {
            UserApi.shared.loginWithKakaoAccount(completion: completion)
        }
    }
    
    func signOut() {
        UserApi.shared.logout {_ in }
    }
    
    private func getMe(_ token: OAuthToken) {
        UserApi.shared.me { user, error in
            if let user = user {
                let sendData = SignInData(
                    type: "K",
                    id: user.id != nil ? String(user.id!) : "",
                    accessToken: token.accessToken,
                    name: user.kakaoAccount?.name ?? "",
                    email: user.kakaoAccount?.email ?? ""
                )
                self.channelListener?.onSuccess(sendData)
            }
            if let error = error {
                self.handleError(error)
            }
        }
    }
    
    private func handleError(_ error: Error?) {
        var message: Messages!
        if let sdkError = error as? SdkError {
            switch sdkError {
            case .ClientFailed(reason: let reason, errorMessage: _):
                switch reason {
                case .Cancelled:
                    message = Messages.signInCancel
                default:
                    message = Messages.clientError
                }
            case .AuthFailed(reason: let reason, errorInfo: _):
                message = Messages.authError
            default:
                message = Messages.signInFail
            }
        } else {
            message = Messages.signInFail
        }
        self.channelListener?.onError(message)
    }
    
    func share(
        templateData: KakaoShareTemplateData,
        listener: ChannelListener
    ) {
        self.channelListener = listener
        if ShareApi.isKakaoTalkSharingAvailable() {
            do {
                let template = try getDefaultTemplate(templateData: templateData)
                let jsonData = (try? SdkJSONEncoder.custom.encode(template))
                let templateObject = SdkUtils.toJsonObject(jsonData!)
                
                ShareApi.shared.shareDefault(templateObject: templateObject!) { sharingResult, error in
                    if let sharingResult = sharingResult {
                        UIApplication.shared.open(sharingResult.url)
                        self.channelListener?.onSuccess(nil)
                    }
                    if let error = error {
                        self.channelListener?.onError(Messages.kakaoShareError)
                    }
                }
            } catch {
                self.channelListener?.onError(Messages.kakaoShareError)
            }
        } else {
            self.channelListener?.onError(Messages.kakaoNotInstallError)
        }
    }
    
    private func getDefaultTemplate(templateData: KakaoShareTemplateData) throws -> Encodable {
        let type = TemplateType(rawValue: templateData.templateType)
        let dictTemplateData = templateData.templateData.value as? [String: Any]
        let jsonData = try JSONSerialization.data(withJSONObject: dictTemplateData!, options: .prettyPrinted)
        let decoder = JSONDecoder()
        
        switch type {
        case .calendar:
            let data = try decoder.decode(KakaoShareCalendarTemplateData.self, from: jsonData)
            return calendarTemplate(data: data)
        case .commerce:
            let data = try decoder.decode(KakaoShareCommerceTemplateData.self, from: jsonData)
            return commerceTemplate(data: data)
        case .feed:
            let data = try decoder.decode(KakaoShareFeedTemplateData.self, from: jsonData)
            return feedTemplate(data: data)
        case .list:
            let data = try decoder.decode(KakaoShareListTemplateData.self, from: jsonData)
            return listTemplate(data: data)
        case .location:
            let data = try decoder.decode(KakaoShareLocationTemplateData.self, from: jsonData)
            return locationTemplate(data: data)
        case .text:
            let data = try decoder.decode(KakaoShareTextTemplateData.self, from: jsonData)
            return textTemplate(data: data)
        case .none:
            let data = try decoder.decode(KakaoShareListTemplateData.self, from: jsonData)
            return listTemplate(data: data)
        }
    }
}
