Map<String, dynamic> asJsonObject(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  throw const FormatException('Expected a JSON object.');
}

List<Object?> asJsonList(Object? value) {
  if (value is List) {
    return value;
  }
  throw const FormatException('Expected a JSON array.');
}

String asString(Object? value, {String fallback = ''}) {
  return value is String ? value : fallback;
}

int asInt(Object? value, {int fallback = 0}) {
  return value is int ? value : fallback;
}

List<String> asStringList(Object? value) {
  if (value is! List) {
    return const [];
  }
  return value.whereType<String>().toList(growable: false);
}
