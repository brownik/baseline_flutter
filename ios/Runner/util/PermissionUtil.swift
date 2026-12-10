import Foundation
import AVFoundation
import Photos
import CoreLocation
import UserNotifications

struct PermissionHandler {
    let checkStatus: () -> Bool
    let requestPermission: () async -> Bool
}

class PermissionUtil: NSObject {
    static let shared = PermissionUtil()
    
    private weak var listener: PermissionResultListener?
    private static var locationManager: CLLocationManager = CLLocationManager()
    private static var locationContinuation: CheckedContinuation<Bool, Never>?
    
    override init() {
        super.init()
        PermissionUtil.locationManager.delegate = self
    }
    
    private let permissionMap: [String: PermissionHandler] = [
        "camera": PermissionHandler(
            checkStatus: {
                AVCaptureDevice.authorizationStatus(for: .video) == .authorized
            },
            requestPermission: {
                await requestCameraPermission()
            }
        ),
        "gallery": PermissionHandler(
            checkStatus: {
                let status = PHPhotoLibrary.authorizationStatus()
                return status == .authorized || status == .limited
            },
            requestPermission: {
                await requestPhotoPermission()
            }
        ),
        "notification": PermissionHandler(
            checkStatus: {
                var authorized = false
                let semaphore = DispatchSemaphore(value: 0)
                UNUserNotificationCenter.current().getNotificationSettings { settings in
                    authorized = settings.authorizationStatus == .authorized
                    semaphore.signal()
                }
                semaphore.wait()
                if authorized {
                    shared.registerForRemoteNotifications()
                }
                return authorized
            },
            requestPermission: {
                await requestNotificationPermission()
            }
        ),
        // 파일 저장은 앱 Documents에 하므로 iOS는 권한이 필요 없다 (Android 9 이하 대응용 이름)
        "storage": PermissionHandler(
            checkStatus: { true },
            requestPermission: { true }
        ),
        "location": PermissionHandler(
            checkStatus: {
                let status = CLLocationManager().authorizationStatus
                return status == .authorizedAlways || status == .authorizedWhenInUse
            },
            requestPermission: {
                await requestLocationPermission()
            }
        )
    ]
    
    func checkPermission(
        permissionNames: [String],
        listener: PermissionResultListener
    ) {
        self.listener = listener
        
        Task {
            let deniedList = checkPermissions(permissionNames)
            
            // 다시 물어볼지는 OS가 판단한다: 각 요청 함수는 .notDetermined일 때만 시스템 팝업을 띄우고
            // 이미 결정된 권한은 현재 상태를 바로 돌려준다.
            if deniedList.isEmpty {
                listener.onPermissionGranted()
            } else {
                await requestPermissions(deniedList) { list in
                    if list.isEmpty {
                        listener.onPermissionGranted()
                    } else {
                        listener.onPermissionDenied(list)
                    }
                }
            }
        }
    }
    
    func requestPermissions(_ permissions: [String], completion: @escaping ([String]) -> Void) async {
        var deniedList: [String] = []
        for name in permissions {
            if let checker = permissionMap[name] {
                if await !checker.requestPermission() {
                    deniedList.append(name)
                }
            } else {
                deniedList.append(name)
            }
        }
        
        completion(deniedList)
    }
    
    func checkPermissions(
        _ permissionNames: [String]
    ) -> [String] {
        var deniedList: [String] = []
        
        for name in permissionNames {
            guard let checker = permissionMap[name]?.checkStatus else {
                deniedList.append(name)
                continue
            }
            
            let granted = checker()
            if !granted {
                deniedList.append(name)
            }
        }
        
        return deniedList
    }
    
    
    private static func requestCameraPermission() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: return true
        case .notDetermined:
            return await withCheckedContinuation { continuation in
                AVCaptureDevice.requestAccess(for: .video) {
                    continuation.resume(returning: $0)
                }
            }
        default: return false
        }
    }
    
    private static func requestPhotoPermission() async -> Bool {
        switch PHPhotoLibrary.authorizationStatus() {
        case .authorized, .limited: return true
        case .notDetermined:
            return await withCheckedContinuation { continuation in
                PHPhotoLibrary.requestAuthorization {
                    continuation.resume(returning: $0 == .authorized || $0 == .limited)
                }
            }
        default: return false
        }
    }
    
    private static func requestNotificationPermission() async -> Bool {
        return await withCheckedContinuation { continuation in
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                if granted {
                    shared.registerForRemoteNotifications()
                }
                continuation.resume(returning: granted)
            }
        }
    }
    
    private static func requestLocationPermission() async -> Bool {
        let manager = locationManager
        let status = manager.authorizationStatus
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            return true
        case .denied, .restricted:
            return false
        case .notDetermined:
            Self.locationManager = manager
            return await withCheckedContinuation { continuation in
                Self.locationContinuation = continuation
                manager.requestWhenInUseAuthorization()
            }
        @unknown default:
            return false
        }
    }
    
    private func registerForRemoteNotifications() {
        DispatchQueue.main.async {
            UIApplication.shared.registerForRemoteNotifications()
        }
    }
}

extension PermissionUtil: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard let continuation = Self.locationContinuation else { return }
        
        let status = manager.authorizationStatus
        switch status {
        case .authorizedAlways, .authorizedWhenInUse:
            continuation.resume(returning: true)
        case .denied, .restricted:
            continuation.resume(returning: false)
        case .notDetermined:
            continuation.resume(returning: false)
        @unknown default:
            continuation.resume(returning: false)
        }
        
        Self.locationContinuation = nil
    }
}
