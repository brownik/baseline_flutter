// 프로젝트 고유 SDK 초기화·채널·URL 처리 등록 지점 (프로젝트 소유, baseline은 최초 템플릿만 제공하고 이후 갱신하지 않음)
import UIKit
import Flutter

enum ProjectHooks {

    /// 공통 Util 초기화 후 호출된다. 프로젝트 고유 SDK(Google 로그인 등)를 초기화한다.
    static func didFinishLaunching(_ application: UIApplication) {}

    /// 공통 채널 등록 후 호출된다. 최초 실행과 restart_app 재시작 때마다 새 messenger로 호출된다.
    static func registerChannels(messenger: FlutterBinaryMessenger) {}

    /// 공통 소셜 로그인(네이버/카카오) URL 처리 전에 호출된다. 처리했으면 true를 반환한다.
    static func handleOpenURL(_ url: URL) -> Bool { false }
}
