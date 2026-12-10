enum ReceiveBridgeKey {
  appConfig('appConfig'), // 앱 정보 전달
  showExitMessage('showExitMessage'), // 종료 전 알림
  exitApp('exitApp'), // 앱 종료
  updateApp('updateApp'), // 앱 업데이트
  getPermission('getPermission'), // 권한 여부 요청
  openSettings('openSettings'), // 설정 창 열기
  getFcmToken('getFcmToken'), // Fcm Token 요청
  signIn('signIn'), // 로그인
  signInSuccess('signInSuccess'), // 로그인 성공
  signOut('signOut'), // 로그아웃
  shareSns('shareSns'), // SNS 공유
  getImage('getImage'), // image 요청
  getLocation('getLocation'), // 현재 위치 요청
  fileDownload('fileDownload'), // 파일 다운로드
  openMap('openMap'), // 지도앱 열기
  putPreference('putPreference'), // Preference 저장
  openImageViewer('openImageViewer'), // 이미지 뷰어 열기
  openExternalUrl('openExternalUrl'), // 외부 브라우저 열기
  // Google Play Zero-Tap Sign-In 복원 (Android 전용, iOS는 reason: unsupported)
  // 요청 data: {requestJson} (서버가 만든 WebAuthn 옵션), 응답: {responseJson, reason, message}
  createRestoreCredential('createRestoreCredential'), // 로그인 직후 복원 키 생성
  getRestoreCredential('getRestoreCredential'), // 새 기기 첫 실행 시 복원 키 응답 조회
  clearRestoreCredential('clearRestoreCredential'); // 로그아웃 시 복원 키 삭제

  const ReceiveBridgeKey(this.key);

  final String key;

  static ReceiveBridgeKey? getKey(String key) {
    for (final e in ReceiveBridgeKey.values) {
      if (e.key == key) return e;
    }
    return null;
  }
}
