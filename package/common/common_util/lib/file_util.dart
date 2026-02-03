import 'dart:io';

String getFileName(String filePath) {
  final separator = Platform.pathSeparator;
  final parts = filePath.split(separator);
  return parts.isNotEmpty ? parts.last : filePath;
}
