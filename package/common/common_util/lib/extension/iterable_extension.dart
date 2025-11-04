extension ListExtension<T> on List<T>? {
  List<T> get copy => List<T>.from(this!);

  bool get isNotNullOrEmpty => this != null && this!.isNotEmpty;

  bool get isNullOrEmpty => this == null || this?.length == 0;
}

extension SetExtension<T> on Set<T>? {
  Set<T> get copy => Set<T>.from(this!);

  bool get isNotNullOrEmpty => this != null && this!.isNotEmpty;
}
