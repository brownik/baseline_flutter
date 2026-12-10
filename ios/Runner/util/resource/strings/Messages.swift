enum Messages {
    // common
    case alaram
    
    // error
    case commonError
    case checkUrlInfoError
    case clientError
    case authError
    case networkError
    
    // download
    case downloadComplete
    case downloadTryError
    case downloadFail
    
    // social
    case signInSuccess
    case signInFail
    case signInCancel
    case kakaoShareError
    case kakaoNotInstallError
    case smsNotInstallError
    
    // firebase
    case fetchRemoteConfigError
    case remoteConfigUnDefineError
    case fcmTokenError

    var value: String {
        switch self {
        case .alaram:
            return "알림"
        case .commonError:
            return "알 수 없는 오류가 발생했습니다.\n잠시 후 다시 시도해주세요."
        case .checkUrlInfoError:
            return "URL정보 확인이 필요합니다."
        case .clientError:
            return "클라이언트 오류가 발생했습니다."
        case .authError:
            return "인증 오류가 발생했습니다."
        case .networkError:
            return "네트워크 오류가 발생했습니다."
        case .downloadComplete:
            return "다운로드가 완료되었습니다."
        case .downloadTryError:
            return "다운로드 시도 중 오류가 발생했습니다."
        case .downloadFail:
            return "다운로드를 실패했습니다."
        case .signInSuccess:
            return "로그인에 성공했습니다."
        case .signInFail:
            return "로그인에 실패했습니다."
        case .signInCancel:
            return "로그인을 취소했습니다."
        case .kakaoShareError:
            return "카카오톡 공유 중 에러가 발생했습니다."
        case .kakaoNotInstallError:
            return "카카오톡이 설치되지 않았습니다."
        case .smsNotInstallError:
            return "SMS 공유 가능한 앱이 설치되지 않았습니다."
        case .fetchRemoteConfigError:
            return "RemoteConfig 정보 초기화 중\n에러가 발생했습니다."
        case .remoteConfigUnDefineError:
            return "RemoteConfig 정보가 정의되지 않았습니다."
        case .fcmTokenError:
            return "FCM Token 정보 초기화 중\n에러가 발생했습니다."
        }
    }
}
