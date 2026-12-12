import 'package:alertphone/core/utils/redaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('redaction', () {
    test('recursively redacts sensitive fields and headers', () {
      final redacted = redactSensitiveData({
        'username': 'demo',
        'password': 'super-secret',
        'profile': {
          'email': 'person@example.com',
          'accessToken': 'access-token',
          'refresh_token': 'refresh-token',
          'details': {'apiKey': 'key'},
        },
      });

      expect(redacted, isA<Map<String, Object?>>());
      final map = redacted! as Map<String, Object?>;
      expect(map['username'], 'demo');
      expect(map['password'], redactedValue);
      final profile = map['profile']! as Map<String, Object?>;
      expect(profile['email'], redactedValue);
      expect(profile['accessToken'], redactedValue);
      expect(profile['refresh_token'], redactedValue);
      final details = profile['details']! as Map<String, Object?>;
      expect(details['apiKey'], redactedValue);

      final headers = redactHeaders({
        'Authorization': 'Bearer secret-token',
        'Cookie': 'session=abc',
        'Accept': 'application/json',
      });
      expect(headers['Authorization'], redactedValue);
      expect(headers['Cookie'], redactedValue);
      expect(headers['Accept'], 'application/json');
    });

    test('redacts tokens in text, query strings, and serialized bodies', () {
      expect(
        redactSensitiveText('Bearer abc.def.ghi'),
        'Bearer $redactedValue',
      );
      expect(
        describeRedactedUri(
          Uri.parse('https://api.test/profile?token=secret&page=2'),
        ),
        'https://api.test/profile?token=$redactedValue&page=2',
      );

      final formatted = formatForLog({
        'message': 'done',
        'accessToken': 'secret-token',
      });
      expect(formatted, contains('done'));
      expect(formatted, isNot(contains('secret-token')));
      expect(formatted, contains(redactedValue));
    });
  });
}
