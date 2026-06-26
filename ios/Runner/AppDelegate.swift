import UIKit
import Flutter
import NidThirdPartyLogin
import KakaoSDKAuth
import KakaoSDKCommon
import restart_app

@main
@objc class AppDelegate: FlutterAppDelegate {

    var commonChannel: CommonChannel!
    var networkChannel: NetworkChannel!
    var firebaseChannel: FirebaseChannel!
    var socialChannel: SocialChannel!
    var fileChannel: FileChannel!

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        GeneratedPluginRegistrant.register(with: self)

        // restart_app은 iOS에서 명시적으로 engine restart를 설정해야 동작.
        // 미설정 시 Restart.restartApp()이 IOS_ENGINE_RESTART_NOT_CONFIGURED로 silent fail.
        // 재시작 후 새 FlutterEngine에 plugin/custom channel을 다시 등록해야 bridge가 살아남.
        RestartAppPlugin.configureEngineRestart(
            registerPlugins: { engine in
                GeneratedPluginRegistrant.register(with: engine)
            },
            // viewControllerInstaller는 새 controller를 window에 부착하기 직전에 호출된다.
            // 이 시점에 채널을 등록하면 main() 실행 전에 새 engine의 binaryMessenger에
            // handler 부착이 완료되어 NetworkBloc 등이 첫 호출부터 정상 동작.
            viewControllerInstaller: { [weak self] window, controller in
                self?.registerCustomChannels(controller: controller)
                window.rootViewController = controller
                window.makeKeyAndVisible()
            }
        )

        // FIXME: 필요한 Util init
        FirebaseUtil.shared.`init`()
        NetworkUtil.shared.`init`()
        NaverUtil.shared.`init`()
        KakaoUtil.shared.`init`()

        configureNotification(application: application)

        let controller = window?.rootViewController as! FlutterViewController
        registerCustomChannels(controller: controller)

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    private func registerCustomChannels(controller: FlutterViewController) {
        self.commonChannel = CommonChannel(controller: controller)
        self.networkChannel = NetworkChannel(controller: controller)
        self.firebaseChannel = FirebaseChannel(controller: controller)
        self.socialChannel = SocialChannel(controller: controller)
        self.fileChannel = FileChannel(controller: controller)
    }
}

extension AppDelegate {
    func configureNotification(application: UIApplication) {
        UNUserNotificationCenter.current().delegate = self
        DispatchQueue.main.async {
            application.registerForRemoteNotifications()
        }
    }
    
    override func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }
    
    override func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        
        if let filePath = userInfo["filePath"] as? String {
            FileUtil.shared.openFile(filePath: filePath)
        }
        
        completionHandler()
    }
}

extension AppDelegate {
    override func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        FirebaseUtil.shared.setApnsToken(token: deviceToken)
    }
}

extension AppDelegate {
    override func application(
        _ app: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey : Any] = [:]
    ) -> Bool {
        if (NidOAuth.shared.handleURL(url) == true) {
            return true
        }
        
        if (AuthApi.isKakaoTalkLoginUrl(url)) {
            return AuthController.handleOpenUrl(url: url)
        }
        
        return super.application(app, open: url, options: options)
    }
}
