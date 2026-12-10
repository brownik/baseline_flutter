import UIKit
import Flutter
import KakaoSDKCommon
import restart_app

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {

    var commonChannel: CommonChannel!
    var networkChannel: NetworkChannel!
    var firebaseChannel: FirebaseChannel!
    var socialChannel: SocialChannel!
    var fileChannel: FileChannel!

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        // restart_app은 iOS에서 명시적으로 engine restart를 설정해야 동작.
        // 미설정 시 Restart.restartApp()이 IOS_ENGINE_RESTART_NOT_CONFIGURED로 silent fail.
        // 재시작으로 생성된 새 FlutterEngine에 plugin과 custom channel을 다시 등록해야 bridge가 살아남는다.
        // registerPlugins는 새 engine이 window에 부착되기 전에 호출된다.
        RestartAppPlugin.configureEngineRestart { [weak self] engine in
            GeneratedPluginRegistrant.register(with: engine)
            self?.registerCustomChannels(messenger: engine.binaryMessenger)
        }

        // FIXME: 필요한 Util init
        FirebaseUtil.shared.`init`()
        NetworkUtil.shared.`init`()
        NaverUtil.shared.`init`()
        KakaoUtil.shared.`init`()
        ProjectHooks.didFinishLaunching(application)

        configureNotification(application: application)

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    // UIScene 라이프사이클에서는 didFinishLaunching 시점에 rootViewController가 없으므로
    // 최초 engine 생성 시점에 plugin과 custom channel을 등록한다.
    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
        registerCustomChannels(messenger: engineBridge.applicationRegistrar.messenger())
    }

    private func registerCustomChannels(messenger: FlutterBinaryMessenger) {
        self.commonChannel = CommonChannel(messenger: messenger)
        self.networkChannel = NetworkChannel(messenger: messenger)
        self.firebaseChannel = FirebaseChannel(messenger: messenger)
        self.socialChannel = SocialChannel(messenger: messenger)
        self.fileChannel = FileChannel(messenger: messenger)
        ProjectHooks.registerChannels(messenger: messenger)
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
        // 푸시 알림 탭: 보관 후 Dart에 알림 (콜드 스타트면 신호는 버려지고 Dart가 웹 준비 후 가져간다)
        if NotificationTapStore.shared.save(userInfo: userInfo) {
            firebaseChannel?.notifyNotificationTap()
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
