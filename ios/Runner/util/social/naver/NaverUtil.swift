import NidThirdPartyLogin

class NaverUtil: NSObject {
    static let shared = NaverUtil()
    
    private var channelListener: ChannelListener? = nil
    
    func `init`() {
        // 5.2.0부터 SDK가 Info.plist를 직접 읽지 않으므로 Info.plist의 Nid* 값을 넘긴다.
        // 프로젝트별 값은 Info.plist에서만 관리한다.
        let info = Bundle.main.infoDictionary ?? [:]
        NidOAuth.shared.initialize(
            appName: info["NidAppName"] as? String ?? "",
            clientId: info["NidClientID"] as? String ?? "",
            clientSecret: info["NidClientSecret"] as? String ?? "",
            urlScheme: info["NidUrlScheme"] as? String ?? ""
        )
    }
    
    func signIn(
        listener: ChannelListener,
    ) {
        self.channelListener = listener
        NidOAuth.shared.requestLogin { result in
            switch result {
            case .success(_):
                if let accessToken = NidOAuth.shared.accessToken,
                   !accessToken.isExpired {
                    self.getUserProfile(accessToken: accessToken)
                } else {
                    self.signIn(listener: listener)
                }
                break
            case .failure(let e):
                self.handleError(e)
                break
            }
        }
    }
    
    func signOut() {
        NidOAuth.shared.logout()
    }
    
    private func getUserProfile(
        accessToken: AccessToken,
    ) {
        NidOAuth.shared.getUserProfile(accessToken: accessToken.tokenString) { result in
            switch result {
            case .success(let profile):
                let sendData = SignInData(
                    type: "N",
                    id: profile["id"] ?? "",
                    accessToken: accessToken.tokenString,
                    name: profile["name"] ?? "",
                    email: profile["email"] ?? "",
                )
                self.channelListener?.onSuccess(sendData)
            case .failure(let e):
                self.handleError(e)
            }
        }
    }
    
    private func handleError(_ error: Error?) {
        var message: Messages!
        if let error = error as? NSError {
            switch error.code {
            case -1:
                message = Messages.commonError
            case 1:
                message = Messages.signInCancel
            case 2:
                message = Messages.authError
            default:
                message = Messages.signInFail
            }
            if error.localizedDescription.contains("cancel") {
                message = Messages.signInCancel
            }
        } else {
            message = Messages.signInFail
        }
        channelListener?.onError(message)
    }
}
