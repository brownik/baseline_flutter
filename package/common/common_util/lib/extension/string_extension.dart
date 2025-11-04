import 'dart:convert';

import 'package:common_util/base_log.dart';

extension StringExtension on String? {
  Map<String, dynamic>? safeJsonCast({
    Map<String, dynamic>? defaultValue,
  }) {
    try {
      if (isNotNullOrEmpty) {
        return jsonDecode(this!);
      } else {
        return defaultValue ?? {};
      }
    } catch (e) {
      BaseLog.debugLog('StringExtension.safeCast: $e');
      return defaultValue ?? null;
    }
  }

  T? safeCast<T>() {
    try {
      return this as T;
    } catch (e) {
      BaseLog.debugLog('type: $T, reason: $e');
      return null;
    }
  }

  String safeGet(int i) {
    if (this != null && i >= 0) {
      return i < this!.length ? this![i] : '';
    } else {
      return '';
    }
  }

  String get dropLast {
    if (this != null) {
      return this!.substring(0, this!.length - 1);
    } else {
      throw StateError('String is null');
    }
  }

  bool get isNotNullOrEmpty => this != null ? this!.isNotEmpty : false;

  bool get isNullOrEmpty => this == null ? true : this!.isEmpty;
}
