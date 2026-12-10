enum PermissionType {
  camera(name: 'camera', description: '카메라'),
  gallery(name: 'gallery', description: '사진첩'),
  bluetooth(name: 'bluetooth', description: '블루투스'),
  location(name: 'location', description: '위치'),
  notification(name: 'notification', description: '알람'),
  // 파일 저장. Android 9(API 28) 이하에서만 실제 권한을 요청하고 그 외에는 항상 허용으로 응답한다.
  storage(name: 'storage', description: '저장공간');

  const PermissionType({
    required this.name,
    required this.description,
  });

  final String name;
  final String description;

  static PermissionType getType(String type) =>
      PermissionType.values.firstWhere(
        (e) => e.name == type,
      );
}
