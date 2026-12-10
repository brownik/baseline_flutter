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
                accessToken: String(describing: credential.identityToken),
                name: credential.fullName?.givenName,
                email: credential.email
            )
            
            PreferencesUtil.shared.put("apple_user_id", value: credential.user)
            PreferencesUtil.shared.put("apple_email", value: credential.email ?? "")
            PreferencesUtil.shared.put("apple_name", value: credential.fullName?.givenName ?? "")
            
            self.channelListener?.onSuccess(sendData)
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
            .first { $0.isKeyWindow }!
    }
}
