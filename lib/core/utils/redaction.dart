import 'dart:convert';

const String redactedValue = '<redacted>';

final RegExp _sensitiveKeyPattern = RegExp(
  r'(password|passwd|pwd|token|secret|api[_-]?key|authorization|cookie|credential|session[_-]?id|private[_-]?key|email|phone)',
  caseSensitive: false,
);

final RegExp _bearerTokenPattern = RegExp(
  r'Bearer\s+[A-Za-z0-9\-._~+/]+=*',
  caseSensitive: false,
);

final RegExp _jwtPattern = RegExp(
  r'\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}(?:\.[A-Za-z0-9_-]{10,})?',
);

bool isSensitiveKey(String key) => _sensitiveKeyPattern.hasMatch(key);

Object? redactSensitiveData(Object? value, {int depth = 0}) {
  if (depth > 8) {
    return '<max-depth>';
  }

  if (value is Map) {
    final result = <String, Object?>{};
    for (final entry in value.entries) {
      final key = entry.key.toString();
      result[key] = isSensitiveKey(key)
          ? redactedValue
          : redactSensitiveData(entry.value, depth: depth + 1);
    }
    return result;
  }

  if (value is Iterable) {
    return value
        .map((item) => redactSensitiveData(item, depth: depth + 1))
        .toList(growable: false);
  }

  if (value is String) {
    return redactSensitiveText(value);
  }

  if (value == null || value is num || value is bool) {
    return value;
  }

  return '<unloggable>';
}

Object? redactBody(Object? body) {
  if (body is String) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map || decoded is List) {
        return redactSensitiveData(decoded);
      }
    } on FormatException {
      // Plain text bodies are redacted below.
    }
    return redactSensitiveText(body);
  }

  return redactSensitiveData(body);
}

String redactSensitiveText(String text) {
  return text
      .replaceAllMapped(_bearerTokenPattern, (_) => 'Bearer $redactedValue')
      .replaceAllMapped(_jwtPattern, (_) => redactedValue);
}

Map<String, Object?> redactHeaders(Map<String, dynamic> headers) {
  return {
    for (final entry in headers.entries)
      entry.key: isSensitiveKey(entry.key)
          ? redactedValue
          : redactSensitiveData(entry.value),
  };
}

String describeRedactedUri(Uri uri) {
  final base = '${uri.scheme}://${uri.host}${uri.path}';
  if (uri.queryParameters.isEmpty) {
    return base;
  }

  final query = uri.queryParameters.entries
      .map(
        (entry) =>
            '${entry.key}=${isSensitiveKey(entry.key) ? redactedValue : entry.value}',
      )
      .join('&');

  return '$base?$query';
}

String formatForLog(Object? value, {int maxLength = 1200}) {
  final redacted = redactBody(value);

  String text;
  if (redacted is String) {
    text = redacted;
  } else {
    try {
      text = jsonEncode(redacted);
    } catch (_) {
      text = redacted.toString();
    }
  }

  if (text.length > maxLength) {
    return '${text.substring(0, maxLength)}...';
  }

  return text;
}
