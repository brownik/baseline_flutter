import UIKit
import Flutter
import NidThirdPartyLogin
import KakaoSDKAuth
import KakaoSDKCommon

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
        
        // FIXME: 필요한 Util init
        FirebaseUtil.shared.`init`()
        NetworkUtil.shared.`init`()
        NaverUtil.shared.`init`()
        KakaoUtil.shared.`init`()
        
        configureNotification(application: application)
        
        let controller = window?.rootViewController as! FlutterViewController
        
        self.commonChannel = CommonChannel(controller: controller)
        self.networkChannel = NetworkChannel(controller: controller)
        self.firebaseChannel = FirebaseChannel(controller: controller)
        self.socialChannel = SocialChannel(controller: controller)
        self.fileChannel = FileChannel(controller: controller)
        
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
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
