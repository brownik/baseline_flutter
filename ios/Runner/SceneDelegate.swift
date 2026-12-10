// 소셜 로그인 URL 콜백을 처리하고 나머지는 Flutter 플러그인으로 전달하는 UIScene 델리게이트
import UIKit
import Flutter
import NidThirdPartyLogin
import KakaoSDKAuth

class SceneDelegate: FlutterSceneDelegate {

    // UIScene 이후에는 AppDelegate의 application(_:open:options:)이 호출되지 않는다.
    // 처리하지 않은 URL은 super로 넘겨야 app_links 등 플러그인이 받는다.
    override func scene(
        _ scene: UIScene,
        openURLContexts URLContexts: Set<UIOpenURLContext>
    ) {
        let unhandled = URLContexts.filter { !handleSocialUrl($0.url) }

        if !unhandled.isEmpty {
            super.scene(scene, openURLContexts: unhandled)
        }
    }

    private func handleSocialUrl(_ url: URL) -> Bool {
        if ProjectHooks.handleOpenURL(url) {
            return true
        }

        if NidOAuth.shared.handleURL(url) == true {
            return true
        }

        if AuthApi.isKakaoTalkLoginUrl(url) {
            return AuthController.handleOpenUrl(url: url)
        }

        return false
    }
}
