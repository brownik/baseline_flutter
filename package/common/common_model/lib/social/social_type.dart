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

  static SocialType getType(String type) => SocialType.values.firstWhere(
        (e) => e.code == type,
      );
}
