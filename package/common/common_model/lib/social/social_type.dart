enum SocialType {
  naver('N'),
  kakao('K'),
  google('G'),
  apple('A'),
  phone('P'),
  etc('');

  const SocialType(
    this.code,
  );

  final String code;

  // 알 수 없는 코드는 etc로 처리 (네이티브가 commonError로 응답)
  static SocialType getType(String type) => SocialType.values.firstWhere(
        (e) => e.code == type,
        orElse: () => SocialType.etc,
      );
}
