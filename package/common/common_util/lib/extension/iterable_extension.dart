extension ListExtension<T> on List<T>? {
  List<T> get copy => List<T>.from(this!);

  bool get isNullOrEmpty => this == null || this!.isEmpty;

  bool get isNotNullOrEmpty => this != null && this!.isNotEmpty;

  T? safeGet(int i) {
    try {
      return this?[i];
    } catch (e) {
      return null;
    }
  }
}

extension SetExtension<T> on Set<T>? {
  Set<T> get copy => Set<T>.from(this!);

  bool get isNullOrEmpty => this == null || this!.isEmpty;

  bool get isNotNullOrEmpty => this != null && this!.isNotEmpty;
}
