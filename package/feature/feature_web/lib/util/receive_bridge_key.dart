enum ReceiveBridgeKey {
  appConfig('appConfig'), // 앱 정보 전달
  showExitMessage('showExitMessage'), // 종료 전 알림
  exitApp('exitApp'), // 앱 종료
  updateApp('updateApp'), // 앱 업데이트
  getPermission('getPermission'), // 권한 여부 요청
  openSettings('openSettings'), // 설정 창 열기
  signIn('login'), // 로그인
  signInSuccess('loginSuccess'), // 로그인 성공
  signOut('logout'), // 로그아웃
  shareSns('shareSns'), // SNS 공유
  kakaoShare('kakaoShare'), // Kakao 공유
  getImage('getImage'), // image 요청
  getLocation('getLocation'), // 현재 위치 요청
  fileDownload('fileDownload'), // 파일 다운로드
  openMap('openMap'); // 지도앱 열기

  const ReceiveBridgeKey(
    this.key,
  );

  final String key;

  static ReceiveBridgeKey getKey(String key) =>
      ReceiveBridgeKey.values.firstWhere(
        (e) => e.key == key,
      );
}
