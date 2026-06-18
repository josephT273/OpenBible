import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/models/user.dart';

void main() {
  group('UserLocal', () {
    test('creates with all fields', () {
      final user = UserLocal(
        id: 'user-1',
        username: 'testuser',
        email: 'test@example.com',
        accessToken: 'token-abc-123',
      );
      expect(user.id, 'user-1');
      expect(user.username, 'testuser');
      expect(user.email, 'test@example.com');
      expect(user.accessToken, 'token-abc-123');
    });

    test('toMap includes all fields', () {
      final user = UserLocal(
        id: 'user-2',
        username: 'johndoe',
        email: 'john@example.com',
        accessToken: 'secret-token',
      );
      final map = user.toMap();
      expect(map['id'], 'user-2');
      expect(map['username'], 'johndoe');
      expect(map['email'], 'john@example.com');
      expect(map['accessToken'], 'secret-token');
    });

    test('fromMap parses correctly', () {
      final user = UserLocal.fromMap({
        'id': 'user-3',
        'username': 'janedoe',
        'email': 'jane@example.com',
        'accessToken': 'another-token',
      });
      expect(user.id, 'user-3');
      expect(user.username, 'janedoe');
      expect(user.email, 'jane@example.com');
      expect(user.accessToken, 'another-token');
    });

    test('fromMap handles missing fields with defaults', () {
      final user = UserLocal.fromMap({
        'id': 'user-4',
      });
      expect(user.id, 'user-4');
      expect(user.username, '');
      expect(user.email, '');
      expect(user.accessToken, '');
    });
  });
}
