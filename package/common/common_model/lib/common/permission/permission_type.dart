enum PermissionType {
  camera(name: 'camera', description: '카메라'),
  gallery(name: 'gallery', description: '사진첩'),
  bluetooth(name: 'bluetooth', description: '블루투스'),
  location(name: 'location', description: '위치'),
  notification(name: 'notification', description: '알람');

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
