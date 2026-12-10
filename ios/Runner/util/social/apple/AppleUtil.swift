import AuthenticationServices

class AppleUtil: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    static let shared = AppleUtil()
    
    private var channelListener: ChannelListener? = nil
    
    func signIn(listener: ChannelListener) {
        self.channelListener = listener
        
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }
    
    func signOut() {
        PreferencesUtil.shared.remove("apple_user_id")
        PreferencesUtil.shared.remove("apple_email")
        PreferencesUtil.shared.remove("apple_name")
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
            let sendData = SignInData(
                type: "A",
                id: credential.user,
                // 이전에는 String(describing:)으로 "Optional(1234 bytes)"가 전달돼 서버가 토큰을 검증할 수 없었다.
                accessToken: credential.identityToken.flatMap { String(data: $0, encoding: .utf8) } ?? "",
                name: credential.fullName?.givenName,
                email: credential.email
            )
            
            PreferencesUtil.shared.put("apple_user_id", value: credential.user)
            PreferencesUtil.shared.put("apple_email", value: credential.email ?? "")
            PreferencesUtil.shared.put("apple_name", value: credential.fullName?.givenName ?? "")
            
            self.channelListener?.onSuccess(sendData)
        } else {
            // Apple ID가 아닌 credential(저장된 암호 등)이면 응답이 없어 Dart가 timeout까지 대기하던 문제
            self.channelListener?.onError(Messages.signInFail)
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        var message: Messages!
        let error = error as NSError
        switch error.code {
        case ASAuthorizationError.canceled.rawValue:
            message = Messages.signInCancel
        default:
            message = Messages.signInCancel
        }
        self.channelListener?.onError(message)
    }
    
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow } ?? ASPresentationAnchor()
    }
}
